# Declarations and functions

`without_unit_tail` drops a body's final `()`, which Rust does not need, and `emit_body`
writes a body. `emit_refinement_uses` writes the checks a refinement on a parameter
lowers to.

```voltaic
import crate.binding.{emit_statement_do, emit_where_locals, is_upper_case, one_tail_expression, statement_do}
import crate.control.{emit_arm, emit_guards, emit_stmts, not_a_word_char}
import crate.datatype.{emit_class, emit_data, emit_errors, emit_instance, emit_member}
import crate.expr.{emit_expr, unparen}
import crate.pattern.pattern_text
import crate.sink.{RUST_INDENT, emit_inline_comment, emit_trivia, pad}

pub(crate) without_unit_tail : &[Stmt] -> bool -> &[Stmt]
without_unit_tail stmts tail =
  | stmts.split_last! is Some split =
    last = split.0
    bare =
      | &last.expr is Expr.Unit { .. } = last.leading.is_empty! and last.trailing.is_none!
      | _                              = false
    draws = stmts.iter!.any (s ->
      | &s.expr is Expr.Draw { .. } = true
      | _                           = false)
    | tail or not bare or draws or split.1.is_empty! = stmts
    | _                                              = split.1
  | _                               = stmts

pub(crate) emit_body : &mut Sink<'_> -> &ClauseBody -> usize -> bool -> bool -> ()
emit_body out body indent tail joinable =
  | body is ClauseBody.Plain block    =
    | tail and statement_do (&block.stmts) is Some found = emit_statement_do out found.0 found.1 found.2 indent
    | _                                                  = emit_stmts out (without_unit_tail (&block.stmts) tail) indent tail
  | body is ClauseBody.Guarded guards = emit_guards out guards indent tail joinable

names_word : &str -> &str -> bool
names_word text word = (text.split not_a_word_char).any (w -> w == word)

emit_refinement_uses : &mut Sink<'_> -> &FnDecl -> usize -> usize -> ()
emit_refinement_uses out f from indent =
  mut refined = String.new!
  it = f.clauses[0].refinements.iter!
  loop
    Some r = it.next! else break
    refined.push_str (&out.source_text r.span)
    refined.push ' '
  | &f.sig.ensures is Some e = refined.push_str (&out.source_text e.span)
  body = out.text_from from
  at   = from
  params = f.sig.params.iter!
  loop
    Some p = params.next! else break
    name = voltaic_ast.rust_word $ &p.name.text
    | names_word (&refined) (&p.name.text) and not names_word (&body) (&name) =
      line = format "{" ".repeat indent}let _ = &{name};"
      out.insert_line at (&line)
      at = at + line.len! + 1
```

`emit_clauses` writes a function's equations. A single equation whose parameters are all
plain binders is the body itself; anything else becomes a `match` over the parameters, one
arm per equation, so rustc checks the equations for exhaustiveness.

```voltaic
pub(crate) emit_clauses : &mut Sink<'_> -> &FnDecl -> usize -> ()
emit_clauses out f base =
  tail   = not f.sig.returns_unit!
  simple = f.clauses.len! == 1 and f.clauses[0].patterns.iter!.all voltaic_ast.Pattern.is_irrefutable
  | simple =
    emit_trivia out (&f.clauses[0].leading) (base + RUST_INDENT)
    from = out.len!
    emit_where_locals out (&f.clauses[0].wheres) (base + RUST_INDENT)
    joinable = f.clauses[0].wheres.is_empty!
    emit_body out (&f.clauses[0].body) (base + RUST_INDENT) tail joinable
    emit_refinement_uses out f from $ base + RUST_INDENT
    ()
  | _      =
    names : Vec String = (f.sig.params.iter!.map (p -> voltaic_ast.rust_word $ &p.name.text)).collect!
    scrutinee =
      | names.as_slice! is [one] = one.clone!
      | names.as_slice! is many  = format "({.join ", " many})"
    pad out (base + RUST_INDENT)
    out.push_str (&format "match {scrutinee} {{\n")
    it = (&f.clauses).into_iter!
    loop
      Some clause = it.next! else break
      row : Vec String = (clause.patterns.iter!.map pattern_text).collect!
      arm =
        | row.as_slice! is [one] = one.clone!
        | row.as_slice! is many  = format "({.join ", " many})"
      emit_arm out clause (&arm) (base + RUST_INDENT * 2) tail
    pad out (base + RUST_INDENT)
    out.push_str "}}\n"
    ()
```

`emit_const` writes a `const` or `static`, and `emit_lazy_static` a module-scope binding
marked `@lazy` as a `LazyLock`.

```voltaic
pub(crate) emit_const : &mut Sink<'_> -> &ConstDecl -> usize -> ()
emit_const out c indent =
  out.unmark!
  emit_trivia out (&c.leading) indent
  out.mark c.span
  pad out indent
  keyword =
    | c.is_static = "static"
    | _           = "const"
  vis   = c.visibility.rust_text!
  value = emit_expr (&c.value) indent
  name  = voltaic_ast.rust_word $ &c.name.text
  out.push_str (&format "{vis}{keyword} {name}: {c.ty.text} = {value};\n")

pub(crate) emit_lazy_static : &mut Sink<'_> -> &FnDecl -> usize -> ()
emit_lazy_static out f indent =
  out.unmark!
  emit_trivia out (&f.leading) indent
  out.mark f.span
  | not is_upper_case (&f.name.text) =
    pad out indent
    out.push_str "#[allow(non_upper_case_globals)]\n"
  name = voltaic_ast.rust_word $ &f.name.text
  ty =
    | &f.sig.ret is Some written = written.text.clone!
    | _                          = "_".to_string!
  vis  = f.visibility.rust_text!
  head = format "{vis}static {name}: std::sync::LazyLock<{ty}> = std::sync::LazyLock::new(|| "
  pad out indent
  | f.clauses.first! is Some clause =
    | (one_tail_expression clause true, clause.wheres.is_empty!) is (Some stmt, true) =
      value = emit_expr (unparen $ &stmt.expr) indent
      out.push_str (&format "{head}{value});\n")
      ()
    | _                                                                               =
      out.push_str (&format "{head}{{\n")
      emit_trivia out (&clause.leading) (indent + RUST_INDENT)
      emit_where_locals out (&clause.wheres) (indent + RUST_INDENT)
      emit_body out (&clause.body) (indent + RUST_INDENT) true false
      out.unmark!
      pad out indent
      out.push_str "}});\n"
      ()
    ()
  | _                               =
    out.push_str (&format "{head}());\n")
    ()
```

`emit_fn` writes a function: its comments, visibility, markers, name and signature, then
its equations.

```voltaic
pub(crate) emit_fn : &mut Sink<'_> -> &FnDecl -> usize -> ()
emit_fn out f indent =
  _locals = BindingScope.enter $ BindingScope.current!
  out.unmark!
  emit_trivia out (&f.leading) indent
  out.mark f.span
  pad out indent
  out.push_str (&f.visibility.rust_text!)
  | f.sig.is_const = out.push_str "const "

  | f.sig.is_async = out.push_str "async "

  | f.sig.is_unsafe = out.push_str "unsafe "

  | &f.sig.abi is Some abi = out.push_str (&format "extern {abi} ")
  out.push_str "fn "
  name = voltaic_ast.rust_word $ &f.name.text
  out.push_str (&name)
  sig = signature (&f.sig) indent
  out.push_str (&sig)
  | sig.contains '\n' =
    out.push '\n'
    pad out indent
    out.push '{'
  | _                 = out.push_str " {{"
  emit_inline_comment out f.trailing.as_ref!
  out.push '\n'
  emit_clauses out f indent
  out.unmark!
  pad out indent
  out.push_str "}}\n"
```

`emit_extern_block` writes an `extern` block, `generics` an instance's generic parameters,
with the target itself among them when it is a bare type variable its `=>` clause binds
(`blanket`, `Display t => Describe t` is `impl<T: Display> Describe for T`, #782),
`emit_import` a `use`, and `emit_inline_rust` a top-level `rust` block.

```voltaic
pub(crate) emit_extern_block : &mut Sink<'_> -> &ExternBlock -> usize -> ()
emit_extern_block out e indent =
  out.mark e.span
  emit_trivia out (&e.leading) indent
  pad out indent
  out.push_str (&format "unsafe extern {e.abi} {{\n")
  inner = indent + 4
  it = (&e.decls).into_iter!
  loop
    Some decl = it.next! else break
    out.mark decl.span
    emit_trivia out (&decl.leading) inner
    pad out inner
    sig  = signature (&decl.sig) inner
    name = voltaic_ast.rust_word $ &decl.name.text
    out.push_str (&format "fn {name}{sig};\n")
  out.unmark!
  pad out indent
  out.push_str "}}\n"

pub(crate) generics : &TypeApp -> &[Constraint] -> String
generics target constraints =
  head : Vec (&str) =
    | blanket target constraints = vec target.head.text.as_str!
    | _                          = Vec.new!
  vars : Vec (&str) = (head.into_iter!.chain target.vars!).collect!
  | vars.is_empty! = String.new!
  | _              =
    params : Vec String = (vars.iter!.map (v ->
      bounds : Vec (&str) = ((constraints.iter!.filter (c -> c.var.text == *v)).map (c -> c.trait_name.text.as_str!)).collect!
      name = TypeApp.rust_name v
      | bounds.is_empty! = name
      | _                =
        joined = bounds.join " + "
        format "{name}: {joined}")).collect!
    joined = params.join ", "
    format "<{joined}>"

pub(crate) blanket : &TypeApp -> &[Constraint] -> bool
blanket target constraints = target.args.is_empty! and constraints.iter!.any (c -> c.var.text == target.head.text)

pub(crate) emit_import : &mut Sink<'_> -> &ImportDecl -> usize -> ()
emit_import out i indent =
  out.unmark!
  emit_trivia out (&i.leading) indent
  out.mark i.span
  pad out indent
  vis = i.visibility.rust_text!
  out.push_str (&format "{vis}use {i.path}")
  | &i.alias is Some alias = out.push_str (&format " as {(voltaic_ast.rust_word (&alias.text))}")
  out.push_str ";\n"

pub(crate) emit_inline_rust : &mut Sink<'_> -> &InlineRust -> usize -> ()
emit_inline_rust out r indent =
  emit_trivia out (&r.leading) indent
  out.mark r.span
  it = r.code.lines!
  loop
    Some text = it.next! else break
    | text.trim!.is_empty! =
      out.push '\n'
      ()
    | _                    =
      pad out indent
      out.push_str text
      out.push '\n'
```

`is_shareable` decides whether a module-scope binding's value can be a `const`, and
`emit_item` dispatches one item to its emitter.

```voltaic
pub(crate) is_shareable : &Expr -> bool
is_shareable (Expr.Num { .. } or Expr.Bool { .. } or Expr.Char { .. } or Expr.StrLit { .. } or Expr.RawLit { .. } or Expr.Path { .. } or Expr.Unit { .. }) = true
is_shareable (Expr.Paren { inner, .. }) = is_shareable inner
is_shareable (Expr.Quantity { value, .. }) = is_shareable value
is_shareable (Expr.Unary { operand, .. }) = is_shareable operand
is_shareable (Expr.Tuple { items, .. } or Expr.List { items, .. }) = items.iter!.all is_shareable
is_shareable _ = false

pub(crate) class Emit
  emit : &Self -> &mut Sink<'_> -> usize -> ()

pub(crate) emit_item : &mut Sink<'_> -> &Item -> usize -> ()
emit_item out item indent =
  | item is Item.Fn f and BindingScope.kind_of (&f.name.text) == Some BindingKind.Shared =
    | shared_const f is Some c = emit_const out (&c) indent
    | shared_const f is None   = emit_fn out f indent
  | item is Item.Fn f and BindingScope.kind_of (&f.name.text) == Some BindingKind.Lazy   = emit_lazy_static out f indent
  | item is Item.Fn f                                                                    = emit_fn out f indent
  | item is Item.Data d                                                                  = d.emit out indent
  | item is Item.Type a                                                                  = a.emit out indent
  | item is Item.Class c                                                                 = c.emit out indent
  | item is Item.Instance i                                                              = i.emit out indent
  | item is Item.Errors e                                                                = e.emit out indent
  | item is Item.Import i                                                                = i.emit out indent
  | item is Item.Module m                                                                = m.emit out indent
  | item is Item.Const c                                                                 = c.emit out indent
  | item is Item.InlineRust r                                                            = r.emit out indent
  | item is Item.Extern e                                                                = e.emit out indent
  | item is Item.PatternSynonym p                                                        =
    out.unmark!
    emit_trivia out (&p.leading) indent
  | item is Item.OperatorDecl o                                                          =
    out.unmark!
    emit_trivia out (&o.leading) indent
  | item is Item.UnitDecl u                                                              = crate.unit.emit_unit_decl out u indent
  | item is Item.Test _                                                                  = unreachable "tests are gathered, not emitted in place"

emit (it Item) out indent = emit_item out it indent

emit (it FnDecl) out indent = emit_fn out it indent

emit (it DataDecl) out indent = emit_data out it indent

emit (it TypeAlias) out indent = emit_type_alias out it indent

emit (it ClassDecl) out indent = emit_class out it indent

emit (it ClassMember) out indent = emit_member out it indent

emit (it InstanceDecl) out indent = emit_instance out it indent

emit (it ErrorsDecl) out indent = emit_errors out it (&["Debug"]) indent

emit (it ImportDecl) out indent = emit_import out it indent

emit (it ModuleDecl) out indent = emit_module out it indent

emit (it ConstDecl) out indent = emit_const out it indent

emit (it InlineRust) out indent = emit_inline_rust out it indent

emit (it ExternBlock) out indent = emit_extern_block out it indent
```

`emit_items` writes a run of items, gathering the `test` blocks into one `#[cfg(test)]`
module at the end, and `emit_module` an inline `module`. `shared_const` turns a
module-scope binding into a `const` when it can be one
([doc 21](<../../../docs/21 - 16 - Module-Scope Bindings.md>)).

```voltaic
pub(crate) emit_items : &mut Sink<'_> -> &[Item] -> usize -> ()
emit_items out items indent =
  tests : Vec (&TestDecl) = (items.iter!.filter_map (item ->
    | item is Item.Test t = Some t
    | _                   = None)).collect!
  written : usize = 0
  it = items.into_iter!
  loop
    Some item = it.next! else break
    is_test =
      | item is Item.Test _ = true
      | _                   = false
    | is_test = ()
    | _       =
      | written > 0 and not out.ends_with "\n\n" =
        out.unmark!
        out.push '\n'
      written += 1
      emit_item out item indent
  | not tests.is_empty! =
    | written > 0 and not out.ends_with "\n\n" =
      out.unmark!
      out.push '\n'
    emit_tests_module out tests indent

pub(crate) emit_module : &mut Sink<'_> -> &ModuleDecl -> usize -> ()
emit_module out m indent =
  out.unmark!
  emit_trivia out (&m.leading) indent
  out.mark m.span
  pad out indent
  vis = m.visibility.rust_text!
  out.push_str (&format "{vis}mod {(voltaic_ast.rust_word (&m.name.text))}")
  | &m.items is Some items =
    out.push_str " {{\n"
    emit_items out items $ indent + RUST_INDENT
    out.unmark!
    pad out indent
    out.push_str "}}\n"
    ()
  | _                      =
    out.push_str ";\n"
    ()

pub(crate) shared_const : &FnDecl -> Option ConstDecl
shared_const decl =
  ty = decl.sig.ret.clone!?
  | decl.clauses.as_slice! is [clause] =
    | &clause.body is ClauseBody.Plain block =
      | block.stmts.as_slice! is [stmt] = Some (ConstDecl
        name: decl.name.clone!
        owner: None
        ty: ty
        value: stmt.expr.clone!
        is_static: false
        inferred: false
        visibility: decl.visibility.clone!
        span: decl.span
        leading: decl.leading.clone!)
      | _                               = None
    | _                                      = None
  | _                                  = None
```

The arrow functions read a function type written in Voltaic, `a -> b`, and write it as
Rust's `impl Fn(a) -> b`, curried when it returns another function.

```voltaic
arrow_at : &str -> Option usize
arrow_at text =
  depth = 0
  index = 0
  bytes = text.as_bytes!
  'done
    loop
      | not (index + 1 < bytes.len!) =
        break
      byte = bytes[index]
      | byte == b'<' or byte == b'(' or byte == b'[' =
        depth += 1

      | byte == b'>' and index > 0 and bytes[index - 1] != b'-' =
        depth -= 1

      | byte == b')' or byte == b']' =
        depth -= 1

      | depth == 0 and byte == b'-' and bytes[index + 1] == b'>' =
        break 'done Some index
      index += 1
    None

pub voltaic_arrow : &str -> bool
voltaic_arrow text =
  | arrow_at text is Some at =
    left = text[0..at].trim!
    not (left.contains "Fn(" or left.contains "FnMut(" or left.contains "FnOnce(" or left.contains "fn(")
  | _                        = false

pub curried_arrow : &str -> bool
curried_arrow text =
  | arrow_at text is Some at =
    | not voltaic_arrow text = false
    | _                      = (arrow_at $ text[at + 2..text.len!].trim!).is_some!
  | _                        = false

param_type : &str -> String
param_type text = arrow_param text "Fn"

pub async_param_type : &str -> String
async_param_type text = arrow_param text "AsyncFn"

arrow_param : &str -> &str -> String
arrow_param text family =
  | arrow_at text is Some at =
    left  = text[0..at].trim!
    right = text[at + 2..text.len!].trim!
    | left.contains "Fn(" or left.contains "FnMut(" or left.contains "FnOnce(" or left.contains "fn(" = text.to_string!
    | left.starts_with '(' and left.ends_with ')'                                                     =
      inner = left[1..left.len! - 1].trim!
      format "impl {family}({inner}) -> {right}"
    | _                                                                                               = format "impl {family}({left}) -> {right}"
  | _                        = text.to_string!
```

`signature` writes a function's parameters, result, generics and `where` clause, breaking
it across lines when it is long. A bound clause and the signature's own `where` share one
Rust `where`, the clause's bounds first, now that a clause can say what only `given` could
([#523](<../../../docs/141 - Names, Records and Declarations.md#43-the-lowering>)).

```voltaic
pub(crate) signature : &Signature -> usize -> String
signature sig indent =
  generic_list =
    | &sig.r#given is Some text = text.clone!
    | sig.generics.is_empty!    = String.new!
    | _                         =
      joined = sig.generics.join ", "
      format "<{joined}>"
  ordered : Vec (&Param) = sig.params.iter!.collect!
  | ordered.iter!.position (p -> p.ty.is_none!) is Some at =
    marked = ordered.remove at
    ordered.insert 0 marked
  params : Vec String = (ordered.iter!.map (p ->
    mut text = voltaic_ast.rust_word $ &p.name.text
    | &p.ty is Some ty =
      text.push_str ": "
      spelled = param_type $ &ty.text
      text.push_str (&spelled)
    text)).collect!
  joined = params.join ", "
  out    = format "{generic_list}({joined})"
  | &sig.ret is Some ret and not sig.returns_unit! =
    out.push_str " -> "
    out.push_str (&ret.text)

  | not sig.bounds.is_empty! =
    padding = " ".repeat indent
    out.push_str (&format "\n{padding}where")
    it = (&sig.bounds).into_iter!
    loop
      Some pair = it.next! else break
      out.push_str (&format "\n{padding}    {pair.0}: {pair.1},")

  | &sig.predicates is Some text and not sig.bounds.is_empty! =
    padding = " ".repeat indent
    out.push_str (&format "\n{padding}    {text},")
  | &sig.predicates is Some text                              =
    padding = " ".repeat indent
    out.push_str (&format "\n{padding}where\n{padding}    {text},")
  | _                                                         = ()
  out
```

`test_slug` turns a test's description into a function name, and `emit_tests_module`
writes the test module. `emit_type_alias` writes a `type`, expanding a synonym's
parameters.

```voltaic
pub(crate) test_slug : &str -> String
test_slug description =
  text    = description.trim_matches '"'
  mut out = String.with_capacity $ text.len!
  it = text.chars!
  loop
    Some ch = it.next! else break
    | ch.is_alphanumeric!   = out.extend ch.to_lowercase!
    | not out.ends_with '_' = out.push '_'
  trimmed = (out.trim_matches '_').to_string!
  | trimmed.is_empty!                                         = "_".to_string!
  | trimmed.chars!.next!.is_some_and (c -> c.is_ascii_digit!) = format "_{trimmed}"
  | _                                                         = trimmed

pub(crate) emit_tests_module : &mut Sink<'_> -> &[&TestDecl] -> usize -> ()
emit_tests_module out tests indent =
  | tests.is_empty! = ()
  | _               =
    out.unmark!
    pad out indent
    out.push_str "#[cfg(test)]\n"
    pad out indent
    out.push_str "mod __vlt_tests {{\n"
    pad out (indent + RUST_INDENT)
    out.push_str "use super::*;\n"
    used : Vec String = Vec.new!
    it = tests.into_iter!
    loop
      Some t = it.next! else break
      base      = test_slug $ &t.description
      mut name  = base.clone!
      mut index = 2
      loop
        | not used.contains (&name) =
          break
        name = format "{base}_{index}"
        index += 1
      used.push name.clone!
      out.unmark!
      out.push '\n'
      emit_trivia out (&t.leading) (indent + RUST_INDENT)
      out.mark t.span
      pad out (indent + RUST_INDENT)
      out.push_str "#[test]\n"
      pad out (indent + RUST_INDENT)
      out.push_str (&format "fn {(voltaic_ast.rust_word (&name))}() {{\n")
      _locals = BindingScope.enter $ BindingScope.current!
      emit_stmts out (&t.body.stmts) (indent + RUST_INDENT * 2) false
      out.unmark!
      pad out (indent + RUST_INDENT)
      out.push_str "}}\n"
    pad out indent
    out.push_str "}}\n"
    ()

synonym_body : &str -> &[&str] -> String
synonym_body text params =
  out      = String.new!
  mut word = String.new!
  it = text.chars!.chain (std.iter.once ' ')
  loop
    Some c = it.next! else break
    | c.is_alphanumeric! or c == '_' = word.push c
    | _                              =
      | params.contains (&word.as_str!) = out.push_str (&voltaic_ast.TypeApp.rust_name (&word))
      | _                               = out.push_str (&word)
      word.clear!
      out.push c
  out.pop!
  out

pub(crate) emit_type_alias : &mut Sink<'_> -> &TypeAlias -> usize -> ()
emit_type_alias out a indent =
  out.mark a.span
  emit_trivia out (&a.leading) indent
  pad out indent
  vis = a.visibility.rust_text!
  written : Vec (&str) =
    | a.owner.is_none! and a.generics.as_ref!.is_some_and (g -> not g.starts_with '<') = (a.generics.iter!.flat_map (g -> g.split_whitespace!)).collect!
    | _                                                                                = Vec.new!
  named : Vec String = (written.iter!.map (w -> voltaic_ast.TypeApp.rust_name w)).collect!
  params =
    | named.is_empty! = String.new!
    | _               = format "<{(.join ", " named)}>"
  body = synonym_body (&a.ty.text) $ written.as_slice!
  out.push_str (&format "{vis}type {(voltaic_ast.rust_word (&a.name.text))}{params} = {body};\n")
```
