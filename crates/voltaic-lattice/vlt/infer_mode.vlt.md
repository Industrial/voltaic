# Mode demands

A parameter's mode is the least of shared, unique and owned that every use of it in the
body allows. This module reads the body for those uses: each one is a demand, and a
binder's mode is the join of its demands. It also lists the method calls made on a
binder, which the call graph needs to raise a caller's mode to its callee's
([raise](raise.vlt.md)). The chain of modes is
[doc 94 §1.1](<../../../docs/94 - 96 - Mode Inference.md#11-the-chain>), and what makes a
use escaping is [leaf 3](<../../../docs/94 - 96 - Mode Inference.md#leaf-3--escape-analysis>).

```voltaic
import voltaic_ast.{Block, ClauseBody, Expr, Pattern}

import crate.mode.Mode
import crate.ty.Ty
```

A `Demand` is one use of a name, with the mode it needs and its span.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Demand
  pub name String
  pub mode Mode
  pub span voltaic_ast.Span
```

`mode_of` joins every demand on a parameter's binder, starting from the least mode.
`mode_with` is the same with the body's result known to be `()` or not: a body whose
result is `()` returns nothing a parameter could escape into, so its last line is read as
a statement, as it already was when a `()` followed it. `binder_of` strips `&`, `&mut`
and `mut` from a parameter's spelling to the name the body uses.

```voltaic
pub mode_of : &str -> &[voltaic_ast.Clause] -> Mode
mode_of name clauses = mode_with name clauses false

pub mode_with : &str -> &[voltaic_ast.Clause] -> bool -> Mode
mode_with name clauses unit =
  wanted = binder_of name
  found  = Mode.least!
  it = (demands_with clauses unit).into_iter!
  loop
    Some demand = it.next! else break
    | demand.name == wanted =
      found = found.join demand.mode
  found

pub binder_of : &str -> &str
binder_of name =
  trimmed = name.trim!
  | trimmed.starts_with "&mut " = trimmed[5..trimmed.len!].trim!
  | trimmed.starts_with '&'     = trimmed[1..trimmed.len!].trim!
  | trimmed.starts_with "mut "  = trimmed[4..trimmed.len!].trim!
  | _                           = trimmed
```

`reached_on` lists the method calls whose receiver is a binder path: the method's name,
the path (a binder then fields, with `INDEXED` for an index), and the call's span. Both
spellings count, `.name recv` and `recv.name ()`. `collect_calls_block` and
`collect_calls` walk every expression form to reach them.

```voltaic
pub INDEXED : &str = "[]"

pub type Reached = (String, Vec String, voltaic_ast.Span)

pub reached_on : &[voltaic_ast.Clause] -> Vec Reached
reached_on clauses =
  found = Vec.new!
  it = clauses.iter!
  loop
    Some clause = it.next! else break
    | &clause.body is ClauseBody.Plain block  =
      collect_calls_block block $ &mut found
      ()
    | &clause.body is ClauseBody.Guarded arms =
      it1 = arms.iter!
      loop
        Some arm = it1.next! else break
        collect_calls_block (&arm.body) $ &mut found
  found

collect_calls_block : &Block -> &mut Vec Reached -> ()
collect_calls_block block found =
  it = block.stmts.iter!
  loop
    Some stmt = it.next! else break
    collect_calls (&stmt.expr) found

collect_calls : &Expr -> &mut Vec Reached -> ()
collect_calls e found =
  | e is Expr.Call { callee, args, span, .. }                                                    =
    | &**callee is Expr.MethodRef { name, .. } and args.last! is Some receiver and root_path receiver is Some path = found.push (name.text.clone!, path, *span)
    | &**callee is Expr.Field { recv, name, .. } and root_path recv is Some path                                   = found.push (name.text.clone!, path, *span)
    | _                                                                                                            = ()
    collect_calls callee found
    it = args.iter!
    loop
      Some a = it.next! else break
      collect_calls a found
  | e is Expr.Dot { recv, name, args, span, .. }                                                 =
    | root_path recv is Some path = found.push (name.text.clone!, path, *span)
    collect_calls recv found
    it = args.iter!
    loop
      Some a = it.next! else break
      collect_calls a found
  | e is Expr.Paren { inner, .. } or Expr.Is { inner, .. }                                       = collect_calls inner found
  | e is Expr.Ascribe { inner, .. } or Expr.Cast { inner, .. } or Expr.ModeAscribe { inner, .. } = collect_calls inner found
  | e is Expr.Binary { lhs, rhs, .. }                                                            =
    collect_calls lhs found
    collect_calls rhs found
  | e is Expr.Unary { operand, .. }                                                              = collect_calls operand found
  | e is Expr.Field { recv, .. }                                                                 = collect_calls recv found
  | e is Expr.Index { recv, index, .. }                                                          =
    collect_calls recv found
    collect_calls index found
  | e is Expr.Assign { target, value, .. }                                                       =
    collect_calls target found
    collect_calls value found
  | e is Expr.Block { body, .. }                                                                 = collect_calls_block body found
  | e is Expr.If { condition, then_block, r#otherwise, .. }                                      =
    it = condition.sources!.into_iter!
    loop
      Some held = it.next! else break
      collect_calls held found
    collect_calls_block then_block found
    | (*r#otherwise).as_ref! is Some other = collect_calls_block other found
  | e is Expr.Try { inner, .. }                                                                  = collect_calls inner found
  | e is Expr.Await { value, .. }                                                                = collect_calls value found
  | e is Expr.Draw { value, .. }                                                                 = collect_calls value found
  | e is Expr.Return { value, .. }                                                               =
    | (*value).as_ref! is Some held = collect_calls held found
  | e is Expr.MacroCall { args, .. }                                                             =
    it = args.iter!
    loop
      Some a = it.next! else break
      collect_calls a found
  | e is Expr.Tuple { items, .. }                                                                =
    it = items.iter!
    loop
      Some item = it.next! else break
      collect_calls item found
  | e is Expr.List { items, .. }                                                                 =
    it = items.iter!
    loop
      Some item = it.next! else break
      collect_calls item found
  | e is Expr.BinaryBuild { fields, tail, .. }                                                   =
    it = fields.iter!
    loop
      Some field = it.next! else break
      collect_calls (&field.value) found
    | tail is Some rest = collect_calls rest found
  | e is Expr.Record { head, fields, base, .. }                                                  =
    collect_calls head found
    it = fields.iter!
    loop
      Some f = it.next! else break
      | f.value.as_ref! is Some held = collect_calls held found
    | base is Some spread = collect_calls spread found
  | e is Expr.Break { value, .. }                                                                =
    | (*value).as_ref! is Some held = collect_calls held found
  | e is Expr.For { source, body, .. }                                                           =
    collect_calls source found
    collect_calls_block body found
  | e is Expr.Loop { body, .. }                                                                  = collect_calls_block body found
  | e is Expr.Case { scrutinee, arms, .. }                                                       =
    collect_calls scrutinee found
    it = arms.iter!
    loop
      Some arm = it.next! else break
      collect_calls (&arm.body) found
  | e is Expr.Lambda { body, .. }                                                                = collect_calls body found
  | e is Expr.Binding b                                                                          =
    collect_calls (&b.value) found
    | &b.r#otherwise is Some fallback = collect_calls_block fallback found
  | _                                                                                            = ()
```

`demands_of` walks every clause body. The last statement of a body is in escaping
position, as is the value of a `return`, a record field, a tuple or list element, and a
non-receiver argument in escaping position. A name read in escaping position demands
`Owned`, and read anywhere else demands `Shared`. An assignment to a name or through its
fields and indexes demands `Unique`, as does a `@unique` mode ascription; `@owned` puts
its operand in escaping position. A method call's receiver, an interpolated value, a condition, a scrutinee
and a loop body are never escaping. A record field written by name alone demands its
binder `Owned`. `demands_with` takes whether the body's result is `()`, and when it is,
no last line is in escaping position. `demands_in` reads one expression whose value escapes,
such as a closure's body, which is what tells a capture the closure consumes from one it
only reads ([`capture`](../../voltaic-driver/vlt/capture.vlt.md), #519).

```voltaic
pub demands_of : &[voltaic_ast.Clause] -> Vec Demand
demands_of clauses = demands_with clauses false

pub demands_with : &[voltaic_ast.Clause] -> bool -> Vec Demand
demands_with clauses unit =
  tail      = not unit
  mut found = Vec.new!
  it = clauses.iter!
  loop
    Some clause = it.next! else break
    | &clause.body is ClauseBody.Plain block  =
      walk_block block found tail
      ()
    | &clause.body is ClauseBody.Guarded arms =
      it1 = arms.iter!
      loop
        Some arm = it1.next! else break
        | arm.condition.as_ref! is Some condition =
          it2 = condition.sources!.into_iter!
          loop
            Some held = it2.next! else break
            walk_expr held found false
        walk_block (&arm.body) found tail
  found

pub demands_in : &Expr -> Vec Demand
demands_in e =
  mut found = Vec.new!
  walk_expr e found true
  found

walk_block : &Block -> &mut Vec Demand -> bool -> ()
walk_block block found escaping =
  n     = block.stmts.len!
  index = 0
  it = block.stmts.iter!
  loop
    Some stmt = it.next! else break
    index += 1
    tail = escaping and index == n
    walk_expr (&stmt.expr) found tail

walk_expr : &Expr -> &mut Vec Demand -> bool -> ()
walk_expr e found escaping =
  | e is Expr.Ident name                                                                =
    mode =
      | escaping = Mode.Owned
      | _        = Mode.Shared
    found.push (Demand name: name.text.clone! mode: mode span: name.span)
  | e is Expr.Assign { target, value, span, .. }                                        =
    | root_name target is Some name = found.push (Demand name: name mode: Mode.Unique span: (*span))
    walk_expr value found false
  | e is Expr.Field { recv, .. }                                                        = walk_expr recv found false
  | e is Expr.Index { recv, index, .. }                                                 =
    walk_expr recv found false
    walk_expr index found false
  | e is Expr.Paren { inner, .. }                                                       = walk_expr inner found escaping
  | e is Expr.Is { inner, .. }                                                          = walk_expr inner found false
  | e is Expr.Ascribe { inner, .. } or Expr.Cast { inner, .. }                          = walk_expr inner found escaping
  | e is Expr.ModeAscribe { inner, mode, span }                                         =
    | mode.text == "unique" and root_name inner is Some name = found.push (Demand name: name mode: Mode.Unique span: (*span))
    walk_expr inner found $ escaping and mode.text == "owned"
  | e is Expr.Binary { lhs, rhs, .. }                                                   =
    walk_expr lhs found false
    walk_expr rhs found false
  | e is Expr.Unary { operand, .. }                                                     = walk_expr operand found false
  | e is Expr.Call { callee, args, .. } and is_method_ref callee and not args.is_empty! =
    | args.last! is Some recv = walk_expr recv found false
    it = args.iter!.take (args.len! - 1)
    loop
      Some a = it.next! else break
      walk_expr a found escaping
  | e is Expr.Call { callee, args, .. }                                                 =
    walk_expr callee found false
    it = args.iter!
    loop
      Some a = it.next! else break
      walk_expr a found escaping
  | e is Expr.Dot { recv, args, .. }                                                    =
    walk_expr recv found false
    it = args.iter!
    loop
      Some a = it.next! else break
      walk_expr a found escaping
  | e is Expr.Record { head, fields, base, .. }                                         =
    walk_expr head found false
    it = fields.iter!
    loop
      Some f = it.next! else break
      | f.value.as_ref! is Some held = walk_expr held found true
      | _                            = found.push (Demand name: f.name.text.clone! mode: Mode.Owned span: f.name.span)
    | base is Some spread = walk_expr spread found true
  | e is Expr.Tuple { items, .. }                                                       =
    it = items.iter!
    loop
      Some item = it.next! else break
      walk_expr item found true
  | e is Expr.List { items, .. }                                                        =
    it = items.iter!
    loop
      Some item = it.next! else break
      walk_expr item found true
  | e is Expr.BinaryBuild { fields, tail, .. }                                          =
    it = fields.iter!
    loop
      Some field = it.next! else break
      walk_expr (&field.value) found false
    | tail is Some rest = walk_expr rest found false
  | e is Expr.Return { value, .. }                                                      =
    | (*value).as_ref! is Some held = walk_expr held found true
  | e is Expr.Block { body, .. }                                                        = walk_block body found escaping
  | e is Expr.If { condition, then_block, r#otherwise, .. }                             =
    it = condition.sources!.into_iter!
    loop
      Some held = it.next! else break
      walk_expr held found false
    walk_block then_block found escaping
    | (*r#otherwise).as_ref! is Some other = walk_block other found escaping
  | e is Expr.Try { inner, .. }                                                         = walk_expr inner found escaping
  | e is Expr.Await { value, .. }                                                       = walk_expr value found escaping
  | e is Expr.Draw { value, .. }                                                        = walk_expr value found false
  | e is Expr.StrInterp { parts, .. }                                                   =
    it = parts.iter!
    loop
      Some part = it.next! else break
      | part is voltaic_ast.StrInterpPart.Interp { expr, .. } = walk_expr expr found false
  | e is Expr.MacroCall { args, .. }                                                    =
    it = args.iter!
    loop
      Some a = it.next! else break
      walk_expr a found false
  | e is Expr.Break { value, .. }                                                       =
    | (*value).as_ref! is Some held = walk_expr held found false
  | e is Expr.For { source, body, .. }                                                  =
    walk_expr source found false
    walk_block body found false
  | e is Expr.Loop { body, .. }                                                         = walk_block body found false
  | e is Expr.Case { scrutinee, arms, .. }                                              =
    walk_expr scrutinee found false
    it = arms.iter!
    loop
      Some arm = it.next! else break
      walk_expr (&arm.body) found escaping
  | e is Expr.Lambda { body, .. }                                                       = walk_expr body found false
  | e is Expr.Binding b                                                                 =
    walk_expr (&b.value) found false
    | &b.r#otherwise is Some fallback = walk_block fallback found escaping
  | _                                                                                   = ()
```

A `Mutation` is one use that needs the binding at its root to be `mut`
([doc 141 §4.2](<../../../docs/140 - 141 - What Is Implicit.md#42-the-lowering>)): the root
name and its span, the span of the place or receiver the use reaches, and how it reaches
the binding. `Rebinds` assigns the name itself, plainly or compound, or takes `&mut` or
`@unique` of it, and needs `mut` whatever the binding holds. `Through` assigns through a
field or an index rooted at it, or takes `&mut` of such a place, and `Calls` calls a method
on the name or on a place rooted at it; both need `mut` only when the binding holds its
value rather than a reference, and `Calls` only when the method takes `&mut self`. `Named`
is a name a `rust` block mentions, which doc 141 §5.7 counts as possibly mutated.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Touch
  = Rebinds
  | Through
  | Calls String
  | Named

@derive Debug Clone PartialEq Eq
pub data Mutation
  pub name  String
  pub at    voltaic_ast.Span
  pub place voltaic_ast.Span
  pub touch Touch
```

`mutations_of` lists the mutating uses in a function's clauses, guards included, and
`mutations_in` those in one expression; `mutated_block` and `mutated` walk every form that
holds an expression, closures among them, since a capture mutated in a closure needs its
binding `mut` too.

```voltaic
pub mutations_of : &[voltaic_ast.Clause] -> Vec Mutation
mutations_of clauses =
  mut found = Vec.new!
  it = clauses.iter!
  loop
    Some clause = it.next! else break
    | &clause.body is ClauseBody.Plain block  = mutated_block block $ found
    | &clause.body is ClauseBody.Guarded arms =
      it1 = arms.iter!
      loop
        Some arm = it1.next! else break
        | arm.condition.as_ref! is Some condition = mutated_condition condition $ found
        mutated_block (&arm.body) $ found
  found

pub mutations_in : &Expr -> Vec Mutation
mutations_in e =
  mut found = Vec.new!
  mutated e $ found
  found

mutated_block : &Block -> &mut Vec Mutation -> ()
mutated_block block found =
  it = block.stmts.iter!
  loop
    Some stmt = it.next! else break
    mutated (&stmt.expr) found

mutated_condition : &voltaic_ast.Condition -> &mut Vec Mutation -> ()
mutated_condition condition found =
  it = condition.sources!.into_iter!
  loop
    Some held = it.next! else break
    mutated held found

mutated_all : &[Expr] -> &mut Vec Mutation -> ()
mutated_all items found =
  it = items.iter!
  loop
    Some item = it.next! else break
    mutated item found

mutated : &Expr -> &mut Vec Mutation -> ()
mutated e found =
  | e is Expr.Assign { target, value, .. }                                                             =
    note_place target found
    mutated target found
    mutated value found
  | e is Expr.Unary { op, operand, .. }                                                                =
    | *op == voltaic_ast.UnaryOp.RefMut or *op == voltaic_ast.UnaryOp.RawMut = note_place operand found
    mutated operand found
  | e is Expr.ModeAscribe { inner, mode, .. }                                                          =
    | mode.text == "unique" = note_place inner found
    mutated inner found
  | e is Expr.Call { callee, args, .. }                                                                =
    | &**callee is Expr.MethodRef { name, .. } and args.last! is Some receiver = note_call receiver (&name.text) found
    | &**callee is Expr.Field { recv, name, .. }                               = note_call recv (&name.text) found
    | _                                                                        = ()
    mutated callee found
    mutated_all args.as_slice! found
  | e is Expr.Dot { recv, name, args, .. }                                                             =
    note_call recv (&name.text) found
    mutated recv found
    mutated_all args.as_slice! found
  | e is Expr.RustHatch { code, span }                                                                 = note_named code (*span) found
  | e is Expr.Paren { inner, .. } or Expr.Is { inner, .. } or Expr.Try { inner, .. }                   = mutated inner found
  | e is Expr.Ascribe { inner, .. } or Expr.Cast { inner, .. }                                         = mutated inner found
  | e is Expr.Binary { lhs, rhs, .. } or Expr.Index { recv = lhs, index = rhs, .. }                    =
    mutated lhs found
    mutated rhs found
  | e is Expr.Field { recv, .. }                                                                       = mutated recv found
  | e is Expr.Await { value, .. } or Expr.Draw { value, .. } or Expr.ArrayRepeat { value, .. }         = mutated value found
  | e is Expr.Return { value, .. } or Expr.Break { value, .. }                                         =
    | (*value).as_ref! is Some held = mutated held found
  | e is Expr.MacroCall { name, args, .. } and WRITERS.contains (&name.as_str!) and not args.is_empty! =
    note_call (&args[0]) "write_fmt" found
    mutated_all args.as_slice! found
  | e is Expr.MacroCall { args = items, .. } or Expr.Tuple { items, .. } or Expr.List { items, .. }    = mutated_all items.as_slice! found
  | e is Expr.UserBinary { lhs, rhs, .. }                                                              =
    mutated lhs found
    mutated rhs found
  | e is Expr.StrInterp { parts, .. }                                                                  =
    it = parts.iter!
    loop
      Some part = it.next! else break
      | part is voltaic_ast.StrInterpPart.Interp { expr, .. } = mutated expr found
  | e is Expr.Record { head, fields, base, .. }                                                        =
    mutated head found
    it = fields.iter!
    loop
      Some f = it.next! else break
      | f.value.as_ref! is Some held = mutated held found
    | base is Some spread = mutated spread found
  | e is Expr.Block { body, .. } or Expr.Loop { body, .. } or Expr.UnsafeBlock { body, .. }            = mutated_block body found
  | e is Expr.AsyncBlock { body, .. } or Expr.TryBlock { body, .. } or Expr.Do { body, .. }            = mutated_block body found
  | e is Expr.BindBlock { body, .. }                                                                   = mutated_block body found
  | e is Expr.If { condition, then_block, r#otherwise, .. }                                            =
    mutated_condition condition found
    mutated_block then_block found
    | (*r#otherwise).as_ref! is Some other = mutated_block other found
  | e is Expr.Ladder { rows, .. }                                                                      =
    it = rows.iter!
    loop
      Some row = it.next! else break
      | row.condition.as_ref! is Some condition = mutated_condition condition found
      mutated_block (&row.body) found
  | e is Expr.For { source, body, .. }                                                                 =
    mutated source found
    mutated_block body found
  | e is Expr.Case { scrutinee, arms, .. }                                                             =
    | arms.iter!.any (a -> ref_mut_in $ &a.pattern) = note_lent scrutinee found
    mutated scrutinee found
    it = arms.iter!
    loop
      Some arm = it.next! else break
      | arm.r#guard.as_ref! is Some condition = mutated_condition condition found
      mutated (&arm.body) found
  | e is Expr.Lambda { body, .. }                                                                      = mutated body found
  | e is Expr.Binding b                                                                                =
    | ref_mut_in $ &b.pattern = note_lent (&b.value) found
    mutated (&b.value) found
    | &b.r#otherwise is Some fallback = mutated_block fallback found
  | _                                                                                                  = ()
```

`note_place` records a place written or borrowed `&mut` or `&raw mut`, each name of a tuple target
separately, since a destructuring assignment `(low, high) = …` from an inner scope writes
every one ([#511](<../../../docs/140 - 141 - What Is Implicit.md#52-the-lowering>)); `note_lent` a value a pattern
holding a `ref mut` binder (`ref_mut_in`) borrows mutably, `(ref mut a, _) = t` or a `case`
arm's, which needs `t` `mut` as a write through it does (#788); `note_call` a method call on a
place, a `write` or `writeln` on one (`WRITERS`) among them, since the macro calls its first
argument's `write_fmt`; and `note_named` each word of a `rust` block that rustc could need to be `mut`.
`may_need_mut` reads that from the word's neighbours: assigned (`=` or a compound
assignment), borrowed `&mut`, indexed, the receiver of a method call, or a macro's first
argument (`write!(out, …)` borrows `out` mutably); `member_may_need_mut` asks the same of
the field after a `.`, and a method call there. A word read any other way, `*p`, `f(p)` or
`w.halves`, is not, so a `rust` block that only reads a local does not make it
`mut` and leave rustc's `unused_mut` warning behind
([doc 141 §5.7](<../../../docs/141 - Names, Records and Declarations.md#57-risks>)). A word
after a `.` is a field or a method, not a local. `root_ident` is the name a place is
rooted at.

```voltaic
note_place : &Expr -> &mut Vec Mutation -> ()
note_place target found =
  | target is Expr.Ident id            = found.push (Mutation name: id.text.clone! at: id.span place: id.span touch: Touch.Rebinds)
  | root_ident target is Some id       = found.push (Mutation name: id.text.clone! at: id.span place: target.span! touch: Touch.Through)
  | target is Expr.Tuple { items, .. } =
    it = items.iter!
    loop
      Some item = it.next! else break
      note_place item found
    ()
  | _                                  = ()

note_lent : &Expr -> &mut Vec Mutation -> ()
note_lent value found =
  | root_ident value is Some id = found.push (Mutation name: id.text.clone! at: id.span place: value.span! touch: Touch.Through)

ref_mut_in : &Pattern -> bool
ref_mut_in p =
  | p is Pattern.RefBinding { mutable, .. }                                                               = *mutable
  | p is Pattern.Apply { args = items, .. } or Pattern.Tuple { items, .. } or Pattern.Slice { items, .. } = items.iter!.any ref_mut_in
  | p is Pattern.Or items                                                                                 = items.iter!.any ref_mut_in
  | p is Pattern.As { inner, .. }                                                                         = ref_mut_in inner
  | p is Pattern.Record { fields, .. }                                                                    = fields.iter!.any (f -> f.pattern.as_ref!.is_some_and ref_mut_in)
  | _                                                                                                     = false

note_call : &Expr -> &str -> &mut Vec Mutation -> ()
note_call recv method found =
  | root_ident recv is Some id = found.push (Mutation
    name: id.text.clone!
    at: id.span
    place: recv.span!
    touch: Touch.Calls $ method.to_string!)

WRITERS : &[&str] = &["write", "writeln"]

note_named : &str -> voltaic_ast.Span -> &mut Vec Mutation -> ()
note_named code span found =
  chars : Vec char = code.chars!.collect!
  at = 0
  loop
    | at >= chars.len! =
      break

    | not_word chars[at] =
      at += 1
      ()
    | _                  =
      start = at
      loop
        | at >= chars.len! or not_word chars[at] =
          break
        at += 1
      | not chars[start].is_ascii_digit! and may_need_mut chars.as_slice! start at =
        word : String = chars[start..at].iter!.collect!
        found.push (Mutation name: word at: span place: span touch: Touch.Named)

may_need_mut : &[char] -> usize -> usize -> bool
may_need_mut chars start end =
  before : String = chars[start.saturating_sub 8..start].iter!.collect!
  after : String  = chars[end..(end + 4).min chars.len!].iter!.collect!
  head            = before.trim_end!
  tail            = after.trim_start!
  | head.ends_with '.' and not head.ends_with ".."                          = false
  | head.ends_with "&mut" or head.ends_with "!("                            = true
  | tail.starts_with "==" or tail.starts_with "=>" or tail.starts_with ".." = false
  | tail.starts_with '.'                                                    = member_may_need_mut chars end
  | _                                                                       = tail.starts_with '=' or tail.starts_with '[' or COMPOUND_ASSIGN.iter!.any (op -> tail.starts_with (*op))

member_may_need_mut : &[char] -> usize -> bool
member_may_need_mut chars end =
  at = end
  loop
    | at >= chars.len! or chars[at] == '.' =
      break
    at += 1
  | at >= chars.len! = false
  | _                =
    at += 1
    loop
      | at >= chars.len! or not_word chars[at] =
        break
      at += 1
    may_need_mut chars at at or (chars[at..chars.len!].iter!.find (c -> not c.is_whitespace!)).is_some_and (c -> *c == '(')

COMPOUND_ASSIGN : [&str; 10] = ["+=", "-=", "*=", "/=", "%=", "|=", "&=", "^=", "<<=", ">>="]

not_word : char -> bool
not_word c = not (c.is_alphanumeric! or c == '_')

root_ident : &Expr -> Option (&voltaic_ast.Ident)
root_ident (Expr.Ident name) = Some name
root_ident (Expr.Field { recv, .. }) = root_ident recv
root_ident (Expr.Index { recv, .. }) = root_ident recv
root_ident (Expr.Paren { inner, .. }) = root_ident inner
root_ident _ = None
```

`returns_unit` says whether a body's result is `()`: its signature writes `()`, or the last
line of every clause is `()` or a saturated call of a function whose settled type ends in
`()`. `unit_last` reads one block's last line, and `ends_in_unit` peels one arrow per
argument off a function's type.

```voltaic
pub returns_unit : &voltaic_ast.Signature -> &[voltaic_ast.Clause] -> &[(String, Ty)] -> bool
returns_unit sig clauses globals =
  | sig.ret.as_ref! is Some written = crate.annotation.read written == Ty.unit!
  | _                               = not clauses.is_empty! and clauses.iter!.all (c -> unit_clause c globals)

unit_clause : &voltaic_ast.Clause -> &[(String, Ty)] -> bool
unit_clause clause globals =
  | &clause.body is ClauseBody.Plain block  = unit_last block globals
  | &clause.body is ClauseBody.Guarded arms = not arms.is_empty! and arms.iter!.all (arm -> unit_last (&arm.body) globals)

unit_last : &Block -> &[(String, Ty)] -> bool
unit_last block globals =
  | block.stmts.last! is Some stmt = unit_expr (&stmt.expr) globals
  | _                              = false

unit_expr : &Expr -> &[(String, Ty)] -> bool
unit_expr e globals =
  | e is Expr.Unit { .. }                                                                                                            = true
  | e is Expr.Paren { inner, .. }                                                                                                    = unit_expr inner globals
  | e is Expr.Call { callee, args, .. } and &**callee is Expr.Ident name and globals.iter!.find (g -> g.0 == name.text) is Some held = ends_in_unit (&held.1) $ args.len!
  | _                                                                                                                                = false

ends_in_unit : &Ty -> usize -> bool
ends_in_unit t arity =
  at   = t.clone!
  left = arity
  'done
    loop
      | left == 0 =
        break
      Ty.Con {
        name,
        args,
      } = at.clone! else break 'done false
      | name != crate.ty.ARROW or args.len! != 2 =
        break 'done false
      at = args[1].clone!
      left -= 1
    at == Ty.unit!
```

`is_method_ref` says whether a callee is a method reference. `root_name` is the binder
an assignment target writes through, and `root_path` the binder and fields of a
receiver. The tests after them cover the join and `binder_of`.

```voltaic
is_method_ref : &Expr -> bool
is_method_ref (Expr.MethodRef { .. }) = true
is_method_ref _ = false

root_name : &Expr -> Option String
root_name (Expr.Ident name) = Some $ name.text.clone!
root_name (Expr.Field { recv, .. }) = ~root_name recv
root_name (Expr.Index { recv, .. }) = ~root_name recv
root_name (Expr.Paren { inner, .. }) = ~root_name inner
root_name _ = None

root_path : &Expr -> Option (Vec String)
root_path (Expr.Ident name) = Some $ vec $ name.text.clone!
root_path (Expr.Field { recv, name, .. }) =
  path = root_path recv
  path.push name.text.clone!
  Some path
root_path (Expr.Index { recv, .. }) =
  path = root_path recv
  path.push INDEXED.to_string!
  Some path
root_path (Expr.Paren { inner, .. }) = ~root_path inner
root_path _ = None

test "a name that is only read wants the cheapest mode"
  demands = [Demand name: "n".to_string! mode: Mode.Shared span: (0, 1)]
  assert_eq demands[0].mode Mode.Shared

test "join over several demands takes the greatest"
  mut found = Mode.least!
  it = [Mode.Shared, Mode.Unique, Mode.Shared].into_iter!
  loop
    Some mode = it.next! else break
    found = found.join mode
  assert_eq found Mode.Unique

test "a demand for a name nobody asked about does not raise the mode"
  demands   = [Demand name: "other".to_string! mode: Mode.Owned span: (0, 1)]
  mut found = Mode.least!
  it = demands.into_iter!
  loop
    Some demand = it.next! else break
    | demand.name == "n" =
      found = found.join demand.mode
  assert_eq found Mode.Shared

test "a receiver parameter's binder is the name the body uses"
  assert_eq (binder_of "&mut self") "self"
  assert_eq (binder_of "&self") "self"
  assert_eq (binder_of "self") "self"

test "an ordinary parameter is its own binder"
  assert_eq (binder_of "spend") "spend"
  assert_eq (binder_of "&mut cursor") "cursor"
```
