# Bindings and `do`

`annotated_binding` reads a binding's type, from its annotation or a type ascription on its
value. `bind_block` writes `do .method` with a body, and the functions after it decide how a
`do` block lowers ([doc 30](<../../../docs/30 - Bind.md>)).

```voltaic
import std.cell.{Cell, RefCell}

import voltaic_ast.where_edges

import crate.control.emit_stmts
import crate.expr.{emit_expr, receiver, unparen}
import crate.item.is_shareable
import crate.pattern.pattern_text
import crate.sink.emit_trivia

pub(crate) annotated_binding : &Binding -> (Option String, &Expr)
annotated_binding b =
  | (&b.ty, &b.value) is (None, Expr.Ascribe { inner, ty, .. }) and not selects_a_container inner = (Some $ ty.text.clone!, inner.as_ref!)
  | (&b.ty, &b.value) is (Some ty, value)                                                         = (Some $ ty.text.clone!, value)
  | (&b.ty, &b.value) is (None, value) and collects_a_sequence (unparen value)                    = (Some $ "Vec<_>".to_string!, value)
  | (&b.ty, &b.value) is (None, value)                                                            = (None, value)

pub(crate) selects_a_container : &Expr -> bool
selects_a_container (Expr.List { .. } or Expr.ArrayRepeat { .. } or Expr.Comprehension { container = Container.Set or Container.Map, .. }) = true
selects_a_container _ = false

pub(crate) collects_a_sequence : &Expr -> bool
collects_a_sequence (Expr.Comprehension { container = Container.Seq, .. }) = true
collects_a_sequence _ = false

pub(crate) bind_block : &Ident -> &[Stmt] -> usize -> String
bind_block method stmts indent =
  | stmts.is_empty! = "()".to_string!
  | stmts.len! == 1 = emit_expr (unparen $ &stmts[0].expr) indent
  | _               =
    head = &stmts[0]
    n    = stmts.len!
    rest = bind_block method (&stmts[1..n]) indent
    name = &method.text
    | &head.expr is Expr.Await { pattern, value, .. } =
      recv = receiver (unparen value) indent
      binder =
        | pattern is Some p = pattern_text p
        | pattern is None   = "_".to_string!
      format "{recv}.{name}(move |{binder}| {rest})"
    | &head.expr is other                             =
      recv = receiver (unparen other) indent
      format "{recv}.{name}(move |_| {rest})"

pub(crate) do_block : DoForm -> String
do_block form =
  | form is DoForm.Unresolved = panic "an unresolved `do` reached the emitter: the driver's `specialise` pass resolves every `do` and `analyse_at` refuses one it cannot"
  | form is DoForm.Statement  = panic "a statement-form `do` is emitted by `emit_body` at a function's tail; `specialise` rewrites every other one to a `try` block"

pub(crate) statement_do : &[Stmt] -> Option (&[Stmt], &Stmt, &Block)
statement_do stmts =
  split = stmts.split_last!?
  | &split.0.expr is Expr.Do { body, form, .. } =
    drawn = split.1.iter!.any (s ->
      | &s.expr is Expr.Draw { .. } = true
      | _                           = false)
    | *form != DoForm.Statement or drawn = None
    | _                                  = Some (split.1, split.0, body)
  | _                                           = None

pub(crate) emit_statement_do : &mut Sink<'_> -> &[Stmt] -> &Stmt -> &Block -> usize -> ()
emit_statement_do out prefix stmt body indent =
  emit_stmts out prefix indent false
  out.mark stmt.span
  emit_trivia out (&stmt.leading) indent
  _bind = BindScope.enter BindMode.Question
  rows  = sequenced body
  emit_stmts out (&rows.stmts) indent true

pub(crate) do_binds : &Expr -> bool
do_binds e =
  | e is Expr.If { r#otherwise, .. }   = r#otherwise.is_some!
  | e is Expr.Loop { body, label, .. } = breaks_with_value body label.as_deref! false
  | _                                  = not e.is_statement_form!

pub(crate) breaks_with_value : &Block -> Option (&str) -> bool -> bool
breaks_with_value body own nested = body.stmts.iter!.any (s -> break_valued (&s.expr) own nested)

pub(crate) break_valued : &Expr -> Option (&str) -> bool -> bool
break_valued e own nested =
  | e is Expr.Break { label, value, .. } and value.is_some!       =
    | label is Some name = own == Some name.as_str!
    | label is None      = not nested
  | e is Expr.For { body, .. } or Expr.Loop { body, .. }          = breaks_with_value body own true
  | e is Expr.Block { body, .. } or Expr.UnsafeBlock { body, .. } = breaks_with_value body own nested
  | e is Expr.Case { arms, .. }                                   = arms.iter!.any (arm -> break_valued (&arm.body) own nested)
  | e is Expr.Ladder { rows, .. }                                 = rows.iter!.any (row -> breaks_with_value (&row.body) own nested)
  | e is other                                                    = other.statement_blocks!.into_iter!.any (b -> breaks_with_value b own nested)
```

`sequenced` turns every statement of a block but the last that yields a value into a draw
with no pattern, so the block sequences its statements as binds. `BindMode` is what `<-` means where it is written, `.await` or `?`, held in a
thread-local that `BindScope` sets for a region.

```voltaic
pub sequenced : &Block -> Block
sequenced body =
  rows = body.clone!
  n    = rows.stmts.len!
  at   = 0
  loop
    | not (at + 1 < n) =
      break
    row = &mut rows.stmts[at]
    | do_binds $ &row.expr =
      value = row.expr.clone!
      span  = value.span!
      row.expr = Expr.Await
        pattern: None
        value: Box.new value
        span: span
    at += 1
  rows

@derive Debug Clone Copy PartialEq Eq Default
pub(crate) data BindMode
  @default
  = Await
  | Question

rust """
  thread_local! {{
    /// What `<-` means right here. [`BindMode::Await`] outside any modifier,
    /// which is the meaning doc 30 gave the token and the one `async fn` keeps.
    static MODE: Cell<BindMode> = const {{ Cell::new(BindMode::Await) }};
  }}
"""

pub(crate) data BindScope
  previous BindMode

pub(crate) BindScope.enter : BindMode -> Self
BindScope.enter mode = BindScope
  previous: MODE.replace mode

pub(crate) BindScope.mode : BindMode
BindScope.mode = MODE.get!

instance Drop BindScope
  drop : &mut Self -> ()
  drop it = MODE.set it.previous
```

A module-scope binding is written as a `const` (`Shared`), a function called at each use
(`Called`), or a lazily initialised static (`Lazy`). `BindingTable` records the kind of each
name in the file, `BindingScope` installs it while the program is emitted, and `classify`
decides the kind of one binding.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub(crate) data BindingKind
  = Shared
  | Called
  | Lazy

rust """
  thread_local! {{
    /// The table in scope, empty outside a [`BindingScope`].
    static IN_SCOPE: RefCell<BindingTable> = RefCell::new(BindingTable::default());
  }}
"""

pub(crate) data BindingScope
  previous BindingTable

pub(crate) BindingScope.enter : BindingTable -> Self
BindingScope.enter table =
  previous = IN_SCOPE.with_borrow_mut (slot -> std.mem.replace slot table)
  BindingScope previous: previous

pub(crate) BindingScope.kind_of : &str -> Option BindingKind
BindingScope.kind_of name = IN_SCOPE.with_borrow (table -> table.kind_of name)

pub(crate) BindingScope.current : BindingTable
BindingScope.current = IN_SCOPE.with_borrow (table -> table.clone!)

pub(crate) BindingScope.declare_lazy : &str -> ()
BindingScope.declare_lazy name =
  _ = IN_SCOPE.with_borrow_mut (table -> table.kinds.insert name.to_string! BindingKind.Lazy)

pub(crate) BindingScope.shadow : &str -> ()
BindingScope.shadow name =
  | BindingScope.kind_of name == Some BindingKind.Lazy =
    _ = IN_SCOPE.with_borrow_mut (table -> table.kinds.remove name)

instance Drop BindingScope
  drop : &mut Self -> ()
  drop it =
    restored = std.mem.take $ &mut it.previous
    _dropped = IN_SCOPE.with_borrow_mut (slot -> std.mem.replace slot restored)

@derive Debug Clone Default
pub(crate) data BindingTable
  kinds (BTreeMap String BindingKind)

  gather : &mut Self -> &[Item] -> &[String] -> &mut Vec String -> ()
  gather items prefix ambiguous =
    each = items.into_iter!
    loop
      Some item = each.next! else break
      | item is Item.Import decl                            =
        marked = decl.leading.iter!
        loop
          Some t = marked.next! else break
          | t.kind == voltaic_ast.TriviaKind.Attribute and t.text.trim!.strip_prefix "lazy " is Some local = it.insert (local.trim!.to_string!) BindingKind.Lazy ambiguous
      | item is Item.Fn decl and classify decl is Some kind =
        bare = decl.name.text.clone!
        it.insert bare.clone! kind ambiguous
        | not prefix.is_empty! =
          mut path = prefix.join "::"
          path.push_str "::"
          path.push_str (&bare)
          it.insert path kind ambiguous
      | item is Item.Module decl                            =
        | &decl.items is Some inner =
          mut nested = prefix.to_vec!
          nested.push decl.name.text.clone!
          it.gather inner (&nested) ambiguous
      | _                                                   = ()

  insert : &mut Self -> String -> BindingKind -> &mut Vec String -> ()
  insert key kind ambiguous =
    | (kinds.insert key.clone! kind).is_some_and (!= kind) = ambiguous.push key

  pub(crate) kind_of : &str -> Option BindingKind
  kind_of name = (kinds.get name).copied!

pub(crate) BindingTable.from_items : &[Item] -> Self
BindingTable.from_items items =
  table     = BindingTable.default!
  ambiguous = Vec.new!
  table.gather items (&[]) (&mut ambiguous)
  it = ambiguous.into_iter!
  loop
    Some name = it.next! else break
    table.kinds.remove (&name)
  table

pub(crate) classify : &FnDecl -> Option BindingKind
classify decl =
  | not decl.sig.params.is_empty!            = None
  | decl.leading.iter!.any (t -> t.is_lazy!) = Some BindingKind.Lazy
  | _                                        =
    | decl.clauses.as_slice! is [clause] =
      | not clause.patterns.is_empty! = None
      | _                             =
        | &clause.body is ClauseBody.Plain block =
          attributed = decl.leading.iter!.any (t -> t.kind == voltaic_ast.TriviaKind.Attribute)
          shared     = not attributed and clause.wheres.is_empty! and block.stmts.len! == 1 and is_shareable (&block.stmts[0].expr) and is_upper_case (&decl.name.text)
          | shared = Some BindingKind.Shared
          | _      = Some BindingKind.Called
        | _                                      = Some BindingKind.Called
    | _                                  = None
```

`binding_text` writes a use of such a name: the `const` itself, a call, or a dereference of
the lazy static.

```voltaic
pub(crate) is_upper_case : &str -> bool
is_upper_case name = name.chars!.any char.is_alphabetic and not name.chars!.any (c -> c.is_ascii_lowercase!)

pub(crate) binding_text : &str -> String
binding_text name =
  | BindingScope.kind_of name is Some (BindingKind.Called) = format "{(voltaic_ast.rust_word name)}()"
  | BindingScope.kind_of name is Some (BindingKind.Lazy)   = format "*{(path_word name)}"
  | _                                                      = path_word name

pub(crate) lazy_name : &Expr -> Option (&str)
lazy_name (Expr.Ident i) = lazy_text $ &i.text
lazy_name (Expr.Path { text, .. }) = lazy_text text
lazy_name _ = None

pub(crate) lazy_text : &str -> Option (&str)
lazy_text name =
  | BindingScope.kind_of name == Some BindingKind.Lazy = Some name
  | _                                                  = None

pub(crate) member_word : &str -> String
member_word name =
  | name == "union" = name.to_string!
  | _               = voltaic_ast.rust_word name

pub(crate) path_word : &str -> String
path_word name =
  | not name.contains "::" = voltaic_ast.rust_word name
  | _                      =
    words : Vec String = ((name.split "::").map member_word).collect!
    words.join "::"
```

`emit_bind` writes a draw. `emit_where_locals` writes a `where` group as `let`s in
dependency order, which `where_order` computes with a depth-first `visit`
([doc 55](<../../../docs/55 - 61 - Where Independence.md>)).

```voltaic
pub(crate) emit_bind : &Option Pattern -> &Expr -> usize -> String
emit_bind pattern value indent =
  postfix =
    | BindScope.mode! is BindMode.Await    = ".await"
    | BindScope.mode! is BindMode.Question = "?"
  inner = unparen value
  text  = receiver inner indent
  recv =
    | inner is Expr.Loop { .. } = format "({text})"
    | _                         = text
  bound = format "{recv}{postfix}"
  | pattern is Some p =
    lowered = pattern_text p
    format "let {lowered} = {bound};"
  | pattern is None   = format "{bound};"

pub(crate) emit_where_locals : &mut Sink<'_> -> &[Stmt] -> usize -> ()
emit_where_locals out wheres indent =
  | wheres.len! < 2 =
    emit_stmts out wheres indent false
    ()
  | _               =
    ordered : Vec Stmt = ((where_order wheres).into_iter!.map (i -> wheres[i].clone!)).collect!
    emit_stmts out ordered indent false
    ()

pub(crate) one_tail_expression : &Clause -> bool -> Option (&Stmt)
one_tail_expression clause tail =
  | not tail = None
  | _        =
    plain = clause.body.plain!?
    | plain.stmts.as_slice! is [stmt] and not stmt.expr.is_statement_form! and stmt.leading.is_empty! and (statement_do $ &plain.stmts).is_none! = Some stmt
    | _                                                                                                                                          = None

pub(crate) where_order : &[Stmt] -> Vec usize
where_order entries =
  n = entries.len!
  bindings : Vec usize = ((entries.iter!.enumerate!.filter (pair ->
    | pair.1.expr is Expr.Binding _ = true
    | _                             = false)).map (pair -> pair.0)).collect!
  | bindings.len! < 2 = (0..n).collect!
  | _                 =
    graph           = where_edges entries
    done : Vec bool = Vec.new!
    done.resize n false
    visiting : Vec bool = Vec.new!
    visiting.resize n false
    sorted = Vec.with_capacity $ bindings.len!
    it = (&bindings).into_iter!
    loop
      Some i = it.next! else break
      visit (*i) (&graph) done visiting $ &mut sorted
    mut queued = sorted.into_iter!
    ((0..n).map (i ->
      | entries[i].expr is Expr.Binding _ = queued.next!.unwrap_or i
      | _                                 = i)).collect!

pub(crate) visit : usize -> &[Vec usize] -> &mut [bool] -> &mut [bool] -> &mut Vec usize -> ()
visit at graph done visiting sorted =
  | done[at] or visiting[at] = ()
  | _                        =
    visiting[at] = true
    it = (&graph[at]).into_iter!
    loop
      Some dep = it.next! else break
      visit (*dep) graph done visiting sorted
    visiting[at] = false
    done[at] = true
    sorted.push at
    ()
```
