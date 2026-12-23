# Names a definition's hash does not depend on

Two definitions that differ only in what their locals are called have the same content
hash. This module is the renaming that makes it so: it walks one declaration, gives every
local and every parameter a positional name, spells every imported name by its full path,
and writes calls in one canonical form. [`hash`](hash.vlt.md) runs it over a copy of each
definition before printing the copy; [doc 112, Content Hashes](<../../../docs/112 - 114 - Content Hashes.md>) has the rule and what it leaves alone.

`Scope` is the state of one walk. `frames` is a stack of binding frames, each a list of
the written name and the name chosen for it; `next` numbers the chosen names; `imports`
maps an imported name to its path. `free` collects every name that resolved outside the
definition and `methods` every method called, which is what the hash's dependency edges
are read from.

```voltaic
import voltaic_ast::{Binding, Pattern, Qualifier, Section, StrInterpPart}

@derive Debug Clone Default PartialEq Eq
pub(crate) data Scope
  frames (Vec (Vec (String, String)))
  next usize
  imports (BTreeMap String String)
  pub(crate) free (Vec String)
  pub(crate) methods (Vec String)

pub(crate) Scope::seeded : BTreeMap String String -> Self
Scope::seeded imports = Scope {
  frames = Vec::new (),
  next = 0,
  imports,
  free = Vec::new (),
  methods = Vec::new (),
}
```

A frame is pushed on the way into a block and popped on the way out. `bind_name` adds a
name to the innermost frame as `__vlt_l<n>`, and `lookup` searches the frames from the
innermost outwards. `bind` renames a binder, reusing the chosen name when the same frame
already holds it and `reuse` is set; `refer` renames a use.

```voltaic
enter : &mut Scope -> ()
enter scope =
  scope.frames.push (Vec::new ())
  ()

leave : &mut Scope -> ()
leave scope =
  scope.frames.pop ()
  ()

bind_name : &mut Scope -> &str -> String
bind_name scope name =
  chosen = format! \-> "__vlt_l{scope.next}"
  scope.next += 1
  | scope.frames.last_mut () is Some frame = frame.push (name.to_string (), chosen.clone ())
  chosen

in_frame : &Scope -> &str -> Option String
in_frame scope name =
  frame = scope.frames.last ()?
  found = frame.iter ().rev ().find (\pair -> pair.0 == name)
  found.map (\pair -> pair.1.clone ())

lookup : &Scope -> &str -> Option String
lookup scope name =
  mut frames = scope.frames.iter ().rev ()
  loop
    Some frame = frames.next () else break
    found = frame.iter ().rev ().find (\pair -> pair.0 == name)
    | found is Some pair =
      return Some $ pair.1.clone ()
  None

binds_a_local : &str -> bool
binds_a_local text = text != "_" && text.chars ().next ().is_some_and (\c -> c.is_lowercase () || c == '_') && text.chars ().all (\c -> c.is_alphanumeric () || c == '_')

bind : &mut Scope -> &mut Ident -> bool -> ()
bind scope ident reuse =
  | !binds_a_local (ident.text.as_str ()) =
    return ()
  held = in_frame scope $ ident.text.as_str ()
  chosen =
    | reuse && held.is_some () = held.unwrap_or_default ()
    | _                        = bind_name scope $ ident.text.as_str ()
  ident.text := chosen
  ()

refer : &mut Scope -> &mut Ident -> ()
refer scope ident =
  local = lookup scope $ ident.text.as_str ()
  | local is Some renamed =
    ident.text := renamed
    return ()
  spelled = respell_path scope $ ident.text.as_str ()
  ident.text := spelled
  ()
```

`respell_path` leaves a path alone when its head is a local, and otherwise replaces an
imported head with the path it was imported from and records the result in `free`.
`respell_type` does the same for each name inside a type's text, and `respell_format` for
the names a format string captures.

```voltaic
pub(crate) respell_path : &mut Scope -> &str -> String
respell_path scope text =
  head = (text.split "::").next ().unwrap_or text
  rest = &text[head.len ()..text.len ()]
  | (lookup scope head).is_some () =
    return text.to_string ()
  spelled =
    | scope.imports.get head is Some path = format! \-> "{path}{rest}"
    | _                                   = text.to_string ()
  scope.free.push (spelled.clone ())
  spelled

pub(crate) respell_type : &mut Scope -> &str -> String
respell_type scope text =
  chars : Vec char = text.chars ().collect ()
  mut out          = String::new ()
  mut at           = 0
  mut gap          = false
  loop
    | !(at < chars.len ()) =
      break
    c = chars[at]
    | c.is_whitespace ()      =
      gap := true
      at += 1
      continue
    | gap && !out.is_empty () = out.push ' '
    gap := false
    | !(c.is_alphabetic () || c == '_') =
      out.push c
      at += 1
      continue
    start = at
    loop
      | !(at < chars.len () && (chars[at].is_alphanumeric () || chars[at] == '_')) =
        break
      at += 1
    word : String = chars[start..at].iter ().collect ()
    qualified     = out.ends_with "::" || out.ends_with '\''
    | qualified =
      out.push_str (word.as_str ())
      continue
    spelled =
      | scope.imports.get (word.as_str ()) is Some path = path.clone ()
      | _                                               = word.clone ()
    | word.chars ().next ().is_some_and char::is_uppercase = scope.free.push (spelled.clone ())
    out.push_str (spelled.as_str ())
  out

respell_format : &Scope -> &str -> String
respell_format scope text =
  chars : Vec char = text.chars ().collect ()
  mut out          = String::new ()
  mut depth        = 0
  mut at           = 0
  loop
    | !(at < chars.len ()) =
      break
    c = chars[at]
    | c == '{' && depth == 0 && at + 1 < chars.len () && chars[at + 1] == '{' =
      out.push '{'
      out.push '{'
      at += 2
      continue
    | c == '{'                                                                =
      depth += 1
      out.push c
      at += 1
      continue
    | c == '}' && depth > 0                                                   =
      depth -= 1
      out.push c
      at += 1
      continue
    | depth == 0 || !(c.is_alphabetic () || c == '_')                         =
      out.push c
      at += 1
      continue
    start = at
    loop
      | !(at < chars.len () && (chars[at].is_alphanumeric () || chars[at] == '_')) =
        break
      at += 1
    word : String = chars[start..at].iter ().collect ()
    after_dot     = out.ends_with '.'
    spelled =
      | after_dot = word.clone ()
      | _         = (lookup scope $ word.as_str ()).unwrap_or (word.clone ())
    out.push_str (spelled.as_str ())
  out
```

`bind_pattern` binds every name a pattern introduces and respells the constructor paths
in it.

```voltaic
pub(crate) bind_pattern : &mut Scope -> &mut Pattern -> bool -> ()
bind_pattern scope p reuse =
  | p is Pattern::Binding ident                                       = bind scope ident reuse
  | p is Pattern::Apply { path, args, .. }                            =
    spelled = respell_path scope $ path.as_str ()
    *path := spelled
    mut it = args.iter_mut ()
    loop
      Some arg = it.next () else break
      bind_pattern scope arg reuse
    ()
  | p is Pattern::Tuple { items, .. } or Pattern::Slice { items, .. } =
    mut it = items.iter_mut ()
    loop
      Some item = it.next () else break
      bind_pattern scope item reuse
    ()
  | p is Pattern::Record { path, fields, .. }                         =
    spelled = respell_path scope $ path.as_str ()
    *path := spelled
    mut it = fields.iter_mut ()
    loop
      Some field = it.next () else break
      | field.pattern.is_none () = field.pattern := Some $ Pattern::Binding $ field.name.clone ()
      Some inner = &mut field.pattern else continue
      bind_pattern scope inner reuse
    ()
  | p is Pattern::As { name, inner, .. }                              =
    bind scope name reuse
    bind_pattern scope inner reuse
  | p is Pattern::NamedRest { name, .. }                              = bind scope name reuse
  | p is Pattern::RefBinding { name, .. }                             = bind scope name reuse
  | p is Pattern::Receiver { binder, ty, .. }                         =
    bind scope binder reuse
    spelled = respell_type scope $ ty.text.as_str ()
    ty.text := spelled
  | p is Pattern::Or alternatives                                     =
    mut first = true
    mut it = alternatives.iter_mut ()
    loop
      Some alternative = it.next () else break
      bind_pattern scope alternative $ reuse || !first
      first := false
    ()
  | p is Pattern::Binary { fields, tail, .. }                         =
    mut it = fields.iter_mut ()
    loop
      Some field = it.next () else break
      bind_pattern scope (&mut field.value) reuse
    | tail is Some rest = bind_pattern scope rest reuse
    ()
  | _                                                                 = ()
  ()
```

The walkers follow the tree. `walk_fn` names each written parameter `__vlt_p<n>` by its
position, walks the signature's types, and then walks each clause in a frame of its own.
`walk_expr` is the dispatcher over expression forms; it calls `canonical_call` first.

```voltaic
pub(crate) walk_block : &mut Scope -> &mut Block -> ()
walk_block scope block =
  enter scope
  mut it = block.stmts.iter_mut ()
  loop
    Some stmt = it.next () else break
    walk_expr scope $ &mut stmt.expr
  leave scope
  ()

walk_condition : &mut Scope -> &mut Condition -> ()
walk_condition scope condition =
  mut it = condition.operands.iter_mut ()
  loop
    Some operand = it.next () else break
    | operand is ConditionOperand::Expr held                   = walk_expr scope held
    | operand is ConditionOperand::Pattern { pattern, source } =
      walk_expr scope source
      bind_pattern scope pattern false
  ()

pub(crate) walk_guard : &mut Scope -> &mut Guard -> ()
walk_guard scope row =
  enter scope
  | &mut row.condition is Some condition = walk_condition scope condition
  walk_block scope $ &mut row.body
  leave scope
  ()

walk_type : &mut Scope -> &mut TypeExpr -> ()
walk_type scope ty =
  spelled = respell_type scope $ ty.text.as_str ()
  ty.text := spelled
  ()

walk_typed : &mut Scope -> &mut Option TypeExpr -> ()
walk_typed scope ty =
  | ty is Some held = walk_type scope held
  ()

undollar : &mut Expr -> ()
undollar e =
  Expr::Call {
    is_dollar,
    ..
  } = e else return ()
  *is_dollar := false
  ()

walk_binding : &mut Scope -> &mut Binding -> bool -> ()
walk_binding scope b reuse =
  walk_expr scope $ &mut b.value
  | &mut b.r#otherwise is Some block = walk_block scope block
  walk_typed scope $ &mut b.ty
  bind_pattern scope (&mut b.pattern) reuse
  ()

pub(crate) walk_fn : &mut Scope -> &mut FnDecl -> ()
walk_fn scope f =
  mut it = f.sig.params.iter_mut ().enumerate ()
  loop
    Some pair = it.next () else break
    at    = pair.0
    param = pair.1
    param.name.text := format! \-> "__vlt_p{at}"
    | &mut param.ty is Some ty = walk_type scope ty
  | &mut f.sig.ret is Some ty = walk_type scope ty
  mut it = f.clauses.iter_mut ()
  loop
    Some clause = it.next () else break
    walk_clause scope clause
  ()

is_receiver : &Pattern -> bool
is_receiver (Pattern::Receiver { .. }) = true
is_receiver _ = false

walk_clause : &mut Scope -> &mut Clause -> ()
walk_clause scope clause =
  enter scope
  | !clause.patterns.first ().is_some_and is_receiver = bind_name scope "it"
  mut it = clause.patterns.iter_mut ()
  loop
    Some p = it.next () else break
    bind_pattern scope p false
  mut it = clause.wheres.iter ()
  loop
    Some stmt = it.next () else break
    Some name = stmt.where_entry_name () else continue
    | binds_a_local $ name.as_str () = bind_name scope $ name.as_str ()
  mut it = clause.wheres.iter_mut ()
  loop
    Some stmt = it.next () else break
    walk_where scope $ &mut stmt.expr
  mut it = clause.refinements.iter_mut ()
  loop
    Some refinement = it.next () else break
    enter scope
    bind scope (&mut refinement.name) false
    walk_expr scope $ &mut refinement.predicate
    leave scope
  | &mut clause.body is ClauseBody::Plain block  = walk_block scope block
  | &mut clause.body is ClauseBody::Guarded rows =
    mut it = rows.iter_mut ()
    loop
      Some row = it.next () else break
      walk_guard scope row
    ()
  leave scope
  ()

walk_where : &mut Scope -> &mut Expr -> ()
walk_where scope e =
  | e is Expr::Binding b         = walk_binding scope b true
  | e is Expr::Item { item, .. } =
    | item.as_mut () is Item::Fn f =
      bind scope (&mut f.name) true
      walk_fn scope f
    ()
  | _                            = walk_expr scope e

pub(crate) walk_exprs : &mut Scope -> &mut [Expr] -> ()
walk_exprs scope items =
  mut it = items.iter_mut ()
  loop
    Some item = it.next () else break
    walk_expr scope item
  ()

pub(crate) walk_expr : &mut Scope -> &mut Expr -> ()
walk_expr scope e =
  canonical_call e
  | e is Expr::Ident ident                                                                    = refer scope ident
  | e is Expr::Path { text, .. }                                                              =
    spelled = respell_path scope $ text.as_str ()
    *text := spelled
  | e is Expr::Call { callee, args, .. }                                                      =
    walk_expr scope callee
    walk_exprs scope args
  | e is Expr::Field { recv, .. }                                                             = walk_expr scope recv
  | e is Expr::Dot { recv, name, args, .. }                                                   =
    scope.methods.push (name.text.clone ())
    walk_expr scope recv
    walk_exprs scope args
  | e is Expr::MethodRef { name, .. }                                                         = scope.methods.push (name.text.clone ())
  | e is Expr::Index { recv, index, .. }                                                      =
    walk_expr scope recv
    walk_expr scope index
  | e is Expr::Binary { lhs, rhs, .. } or Expr::UserBinary { lhs, rhs, .. }                   =
    walk_expr scope lhs
    walk_expr scope rhs
  | e is Expr::Over { function, place, .. }                                                   =
    walk_expr scope function
    walk_expr scope place
  | e is Expr::Unary { operand, .. }                                                          = walk_expr scope operand
  | e is Expr::Paren { inner, .. } or Expr::Is { inner, .. } or Expr::Try { inner, .. }       = walk_expr scope inner
  | e is Expr::ModeAscribe { inner, .. }                                                      = walk_expr scope inner
  | e is Expr::Ascribe { inner, ty, .. } or Expr::Cast { inner, ty, .. }                      =
    walk_expr scope inner
    walk_type scope ty
  | e is Expr::Lambda { params, body, .. }                                                    =
    enter scope
    mut it = params.iter_mut ()
    loop
      Some param = it.next () else break
      bind scope (&mut param.name) false
      | &mut param.ty is Some ty = walk_type scope ty
    walk_expr scope body
    leave scope
  | e is Expr::AsyncBlock { body, .. } or Expr::UnsafeBlock { body, .. }                      = walk_block scope body
  | e is Expr::TryBlock { body, .. } or Expr::BindBlock { body, .. } or Expr::Do { body, .. } = walk_block scope body
  | e is Expr::Block { body, .. } or Expr::Loop { body, .. }                                  = walk_block scope body
  | e is Expr::StrInterp { parts, .. }                                                        =
    mut it = parts.iter_mut ()
    loop
      Some part = it.next () else break
      | part is StrInterpPart::Interp { expr, .. } = walk_expr scope expr
    ()
  | e is Expr::Tuple { items, .. } or Expr::List { items, .. }                                = walk_exprs scope items
  | e is Expr::ArrayRepeat { value, count, .. }                                               =
    walk_expr scope value
    walk_expr scope count
  | e is Expr::BinaryBuild { fields, tail, .. }                                               =
    mut it = fields.iter_mut ()
    loop
      Some field = it.next () else break
      walk_expr scope $ &mut field.value
    | tail is Some rest = walk_expr scope rest
  | e is Expr::Record { head, fields, base, .. }                                              =
    walk_expr scope head
    mut it = fields.iter_mut ()
    loop
      Some field = it.next () else break
      | &mut field.value is Some value = walk_expr scope value
      | _                              =
        Some local = lookup scope $ field.name.text.as_str () else continue
        field.value := Some $ Expr::Ident $ Ident {
          text = local,
          span = field.name.span,
        }
    | base is Some spread = walk_expr scope spread
    ()
  | e is Expr::Comprehension { element, qualifiers, .. }                                      =
    enter scope
    mut it = qualifiers.iter_mut ()
    loop
      Some q = it.next () else break
      | q is Qualifier::Draw { pattern, source } =
        walk_expr scope source
        bind_pattern scope pattern false
      | q is Qualifier::Guard held               = walk_expr scope held
    walk_expr scope element
    leave scope
  | e is Expr::If { condition, then_block, r#otherwise, .. }                                  =
    enter scope
    walk_condition scope condition
    walk_block scope then_block
    leave scope
    | r#otherwise is Some other = walk_block scope other
    ()
  | e is Expr::Section { section, .. }                                                        =
    | section is Section::Right { operand, .. } or Section::Left { operand, .. } = walk_expr scope operand
    ()
  | e is Expr::Case { scrutinee, arms, .. }                                                   =
    walk_expr scope scrutinee
    mut it = arms.iter_mut ()
    loop
      Some arm = it.next () else break
      enter scope
      bind_pattern scope (&mut arm.pattern) false
      walk_typed scope $ &mut arm.ty
      | &mut arm.r#guard is Some condition = walk_condition scope condition
      walk_expr scope $ &mut arm.body
      leave scope
    ()
  | e is Expr::Ladder { rows, .. }                                                            =
    mut it = rows.iter_mut ()
    loop
      Some row = it.next () else break
      walk_guard scope row
    ()
  | e is Expr::Quantity { value, .. }                                                         = walk_expr scope value
  | e is Expr::Binding b                                                                      = walk_binding scope b false
  | e is Expr::Item { item, .. }                                                              =
    | item.as_mut () is Item::Fn f =
      bind scope (&mut f.name) false
      walk_fn scope f
    ()
  | e is Expr::Return { value, .. } or Expr::Break { value, .. }                              =
    | value is Some held = walk_expr scope held
    ()
  | e is Expr::Draw { name, value, .. }                                                       =
    walk_expr scope value
    bind scope name false
  | e is Expr::Await { pattern, value, .. }                                                   =
    walk_expr scope value
    | pattern is Some held = bind_pattern scope held false
    ()
  | e is Expr::Assign { target, value, .. }                                                   =
    walk_expr scope value
    walk_expr scope target
  | e is Expr::For { binder, source, body, cursor, .. }                                       =
    walk_expr scope source
    enter scope
    bind scope binder false
    | cursor is Some held = bind scope held false
    walk_block scope body
    leave scope
  | e is Expr::MacroCall { args, .. }                                                         =
    mut it = args.iter_mut ()
    loop
      Some arg = it.next () else break
      | arg is Expr::StrLit { value, .. } =
        spelled = respell_format scope $ value.as_str ()
        *value := spelled
      | _                                 = walk_expr scope arg
    ()
  | _                                                                                         = ()
  ()
```

`canonical_call` removes three differences of spelling that build to the same Rust: a
method written as a function, an application through `$`, and parentheses around an
argument that is already atomic.

```voltaic
canonical_call : &mut Expr -> ()
canonical_call e =
  method_call e
  undollar e
  | e is Expr::Call { args, .. } or Expr::Dot { args, .. } =
    mut it = args.iter_mut ()
    loop
      Some arg = it.next () else break
      wrapped arg
    ()
  ()

method_call : &mut Expr -> ()
method_call e =
  Expr::Call {
    callee,
    args,
    span,
    ..
  } = e else return ()
  Expr::Field {
    recv,
    name,
    ..
  } = callee.as_ref () else return ()
  rebuilt = Expr::Dot {
    recv = recv.clone (),
    name = name.clone (),
    args = args.clone (),
    span = *span,
  }
  *e := rebuilt
  ()

wrapped : &mut Expr -> ()
wrapped arg =
  | atomic $ peeled arg       =
    bare = (peeled arg).clone ()
    *arg := bare
    return ()
  | arg is Expr::Paren { .. } =
    return ()
  span = arg.span ()
  held = std::mem::replace arg (Expr::Unit {
    span,
  })
  *arg := Expr::Paren {
    inner = Box::new held,
    span,
  }
  ()

peeled : &Expr -> &Expr
peeled e =
  | e is Expr::Paren { inner, .. } = peeled $ inner.as_ref ()
  | _                              = e

atomic : &Expr -> bool
atomic (Expr::Ident _ or Expr::Path { .. } or Expr::Num { .. } or Expr::Bool { .. } or Expr::Char { .. } or Expr::StrLit { .. } or Expr::RawLit { .. } or Expr::Unit { .. } or Expr::Tuple { .. } or Expr::List { .. } or Expr::StrInterp { .. } or Expr::SelfField { .. } or Expr::SelfType { .. }) = true
atomic _ = false
```
