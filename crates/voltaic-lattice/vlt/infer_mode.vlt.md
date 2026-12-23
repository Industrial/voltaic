# Mode demands

A parameter's mode is the least of shared, unique and owned that every use of it in the
body allows. This module reads the body for those uses: each one is a demand, and a
binder's mode is the join of its demands. It also lists the method calls made on a
binder, which the call graph needs to raise a caller's mode to its callee's
([raise](raise.vlt.md)). The chain of modes is
[doc 94 §1.1](<../../../docs/94 - 96 - Mode Inference.md#11-the-chain>), and what makes a
use escaping is [leaf 3](<../../../docs/94 - 96 - Mode Inference.md#leaf-3--escape-analysis>).

```voltaic
import voltaic_ast::{Block, ClauseBody, Expr}

import crate::mode::Mode
```

A `Demand` is one use of a name, with the mode it needs and its span.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Demand
  pub name String
  pub mode Mode
  pub span voltaic_ast::Span
```

`mode_of` joins every demand on a parameter's binder, starting from the least mode.
`binder_of` strips `&`, `&mut` and `mut` from a parameter's spelling to the name the
body uses.

```voltaic
pub mode_of : &str -> &[voltaic_ast::Clause] -> Mode
mode_of name clauses =
  wanted    = binder_of name
  mut found = Mode::least ()
  mut it = (demands_of clauses).into_iter ()
  loop
    Some demand = it.next () else break
    | demand.name == wanted =
      found := found.join demand.mode
  found

pub binder_of : &str -> &str
binder_of name =
  trimmed = name.trim ()
  | trimmed.starts_with "&mut " =
    return trimmed[5..trimmed.len ()].trim ()

  | trimmed.starts_with '&' =
    return trimmed[1..trimmed.len ()].trim ()

  | trimmed.starts_with "mut " =
    return trimmed[4..trimmed.len ()].trim ()
  trimmed
```

`reached_on` lists the method calls whose receiver is a binder path: the method's name,
the path (a binder then fields, with `INDEXED` for an index), and the call's span. Both
spellings count, `.name recv` and `recv.name ()`. `collect_calls_block` and
`collect_calls` walk every expression form to reach them.

```voltaic
pub const INDEXED : &str = "[]"

pub type Reached = (String, Vec String, voltaic_ast::Span)

pub reached_on : &[voltaic_ast::Clause] -> Vec Reached
reached_on clauses =
  mut found = Vec::new ()
  mut it = clauses.iter ()
  loop
    Some clause = it.next () else break
    | &clause.body is ClauseBody::Plain block  =
      collect_calls_block block $ &mut found
      ()
    | &clause.body is ClauseBody::Guarded arms =
      mut it1 = arms.iter ()
      loop
        Some arm = it1.next () else break
        collect_calls_block (&arm.body) $ &mut found
  found

collect_calls_block : &Block -> &mut Vec Reached -> ()
collect_calls_block block found =
  mut it = block.stmts.iter ()
  loop
    Some stmt = it.next () else break
    collect_calls (&stmt.expr) found
  ()

collect_calls : &Expr -> &mut Vec Reached -> ()
collect_calls e found =
  | e is Expr::Call { callee, args, span, .. }                                                      =
    | &**callee is Expr::MethodRef { name, .. } && args.last () is Some receiver && root_path receiver is Some path = found.push (name.text.clone (), path, *span)
    | &**callee is Expr::Field { recv, name, .. } && root_path recv is Some path                                    = found.push (name.text.clone (), path, *span)
    | _                                                                                                             = ()
    collect_calls callee found
    mut it = args.iter ()
    loop
      Some a = it.next () else break
      collect_calls a found
  | e is Expr::Dot { recv, name, args, span, .. }                                                   =
    | root_path recv is Some path = found.push (name.text.clone (), path, *span)
    collect_calls recv found
    mut it = args.iter ()
    loop
      Some a = it.next () else break
      collect_calls a found
  | e is Expr::Paren { inner, .. } or Expr::Is { inner, .. }                                        = collect_calls inner found
  | e is Expr::Ascribe { inner, .. } or Expr::Cast { inner, .. } or Expr::ModeAscribe { inner, .. } = collect_calls inner found
  | e is Expr::Binary { lhs, rhs, .. }                                                              =
    collect_calls lhs found
    collect_calls rhs found
  | e is Expr::Unary { operand, .. }                                                                = collect_calls operand found
  | e is Expr::Field { recv, .. }                                                                   = collect_calls recv found
  | e is Expr::Index { recv, index, .. }                                                            =
    collect_calls recv found
    collect_calls index found
  | e is Expr::Assign { target, value, .. }                                                         =
    collect_calls target found
    collect_calls value found
  | e is Expr::Block { body, .. }                                                                   = collect_calls_block body found
  | e is Expr::If { condition, then_block, r#otherwise, .. }                                        =
    mut it = condition.sources ().into_iter ()
    loop
      Some held = it.next () else break
      collect_calls held found
    collect_calls_block then_block found
    | (*r#otherwise).as_ref () is Some other = collect_calls_block other found
  | e is Expr::Try { inner, .. }                                                                    = collect_calls inner found
  | e is Expr::Await { value, .. }                                                                  = collect_calls value found
  | e is Expr::Draw { value, .. }                                                                   = collect_calls value found
  | e is Expr::Return { value, .. }                                                                 =
    | (*value).as_ref () is Some held = collect_calls held found
  | e is Expr::MacroCall { args, .. }                                                               =
    mut it = args.iter ()
    loop
      Some a = it.next () else break
      collect_calls a found
  | e is Expr::Tuple { items, .. }                                                                  =
    mut it = items.iter ()
    loop
      Some item = it.next () else break
      collect_calls item found
  | e is Expr::List { items, .. }                                                                   =
    mut it = items.iter ()
    loop
      Some item = it.next () else break
      collect_calls item found
  | e is Expr::BinaryBuild { fields, tail, .. }                                                     =
    mut it = fields.iter ()
    loop
      Some field = it.next () else break
      collect_calls (&field.value) found
    | tail is Some rest = collect_calls rest found
  | e is Expr::Record { head, fields, base, .. }                                                    =
    collect_calls head found
    mut it = fields.iter ()
    loop
      Some f = it.next () else break
      | f.value.as_ref () is Some held = collect_calls held found
    | base is Some spread = collect_calls spread found
  | e is Expr::Break { value, .. }                                                                  =
    | (*value).as_ref () is Some held = collect_calls held found
  | e is Expr::For { source, body, .. }                                                             =
    collect_calls source found
    collect_calls_block body found
  | e is Expr::Loop { body, .. }                                                                    = collect_calls_block body found
  | e is Expr::Case { scrutinee, arms, .. }                                                         =
    collect_calls scrutinee found
    mut it = arms.iter ()
    loop
      Some arm = it.next () else break
      collect_calls (&arm.body) found
  | e is Expr::Lambda { body, .. }                                                                  = collect_calls body found
  | e is Expr::Binding b                                                                            =
    collect_calls (&b.value) found
    | &b.r#otherwise is Some fallback = collect_calls_block fallback found
  | _                                                                                               = ()
  ()
```

`demands_of` walks every clause body. The last statement of a body is in escaping
position, as is the value of a `return`, a record field, a tuple or list element, and a
non-receiver argument in escaping position. A name read in escaping position demands
`Owned`, and read anywhere else demands `Shared`. An assignment to a name or through its
fields and indexes demands `Unique`, as does a `@unique` mode ascription; `@owned` puts
its operand in escaping position. A method call's receiver, a condition, a scrutinee
and a loop body are never escaping. A record field written by name alone demands its
binder `Owned`.

```voltaic
pub demands_of : &[voltaic_ast::Clause] -> Vec Demand
demands_of clauses =
  mut found = Vec::new ()
  mut it = clauses.iter ()
  loop
    Some clause = it.next () else break
    | &clause.body is ClauseBody::Plain block  =
      walk_block block (&mut found) true
      ()
    | &clause.body is ClauseBody::Guarded arms =
      mut it1 = arms.iter ()
      loop
        Some arm = it1.next () else break
        | arm.condition.as_ref () is Some condition =
          mut it2 = condition.sources ().into_iter ()
          loop
            Some held = it2.next () else break
            walk_expr held (&mut found) false
        walk_block (&arm.body) (&mut found) true
  found

walk_block : &Block -> &mut Vec Demand -> bool -> ()
walk_block block found escaping =
  n         = block.stmts.len ()
  mut index = 0
  mut it = block.stmts.iter ()
  loop
    Some stmt = it.next () else break
    index += 1
    tail = escaping && index == n
    walk_expr (&stmt.expr) found tail
  ()

walk_expr : &Expr -> &mut Vec Demand -> bool -> ()
walk_expr e found escaping =
  | e is Expr::Ident name                                                             =
    mode =
      | escaping = Mode::Owned
      | _        = Mode::Shared
    found.push (Demand {
      name = name.text.clone (),
      mode,
      span = name.span,
    })
  | e is Expr::Assign { target, value, span, .. }                                     =
    | root_name target is Some name = found.push (Demand {
      name,
      mode = Mode::Unique,
      span = *span,
    })
    walk_expr value found false
  | e is Expr::Field { recv, .. }                                                     = walk_expr recv found false
  | e is Expr::Index { recv, index, .. }                                              =
    walk_expr recv found false
    walk_expr index found false
  | e is Expr::Paren { inner, .. }                                                    = walk_expr inner found escaping
  | e is Expr::Is { inner, .. }                                                       = walk_expr inner found false
  | e is Expr::Ascribe { inner, .. } or Expr::Cast { inner, .. }                      = walk_expr inner found escaping
  | e is Expr::ModeAscribe { inner, mode, span }                                      =
    | mode.text == "unique" && root_name inner is Some name = found.push (Demand {
      name,
      mode = Mode::Unique,
      span = *span,
    })
    walk_expr inner found $ escaping && mode.text == "owned"
  | e is Expr::Binary { lhs, rhs, .. }                                                =
    walk_expr lhs found false
    walk_expr rhs found false
  | e is Expr::Unary { operand, .. }                                                  = walk_expr operand found false
  | e is Expr::Call { callee, args, .. } && is_method_ref callee && !args.is_empty () =
    | args.last () is Some recv = walk_expr recv found false
    mut it = args.iter ().take (args.len () - 1)
    loop
      Some a = it.next () else break
      walk_expr a found escaping
  | e is Expr::Call { callee, args, .. }                                              =
    walk_expr callee found false
    mut it = args.iter ()
    loop
      Some a = it.next () else break
      walk_expr a found escaping
  | e is Expr::Dot { recv, args, .. }                                                 =
    walk_expr recv found false
    mut it = args.iter ()
    loop
      Some a = it.next () else break
      walk_expr a found escaping
  | e is Expr::Record { head, fields, base, .. }                                      =
    walk_expr head found false
    mut it = fields.iter ()
    loop
      Some f = it.next () else break
      | f.value.as_ref () is Some held = walk_expr held found true
      | _                              = found.push (Demand {
        name = f.name.text.clone (),
        mode = Mode::Owned,
        span = f.name.span,
      })
    | base is Some spread = walk_expr spread found true
  | e is Expr::Tuple { items, .. }                                                    =
    mut it = items.iter ()
    loop
      Some item = it.next () else break
      walk_expr item found true
  | e is Expr::List { items, .. }                                                     =
    mut it = items.iter ()
    loop
      Some item = it.next () else break
      walk_expr item found true
  | e is Expr::BinaryBuild { fields, tail, .. }                                       =
    mut it = fields.iter ()
    loop
      Some field = it.next () else break
      walk_expr (&field.value) found false
    | tail is Some rest = walk_expr rest found false
  | e is Expr::Return { value, .. }                                                   =
    | (*value).as_ref () is Some held = walk_expr held found true
  | e is Expr::Block { body, .. }                                                     = walk_block body found escaping
  | e is Expr::If { condition, then_block, r#otherwise, .. }                          =
    mut it = condition.sources ().into_iter ()
    loop
      Some held = it.next () else break
      walk_expr held found false
    walk_block then_block found escaping
    | (*r#otherwise).as_ref () is Some other = walk_block other found escaping
  | e is Expr::Try { inner, .. }                                                      = walk_expr inner found escaping
  | e is Expr::Await { value, .. }                                                    = walk_expr value found escaping
  | e is Expr::Draw { value, .. }                                                     = walk_expr value found false
  | e is Expr::MacroCall { args, .. }                                                 =
    mut it = args.iter ()
    loop
      Some a = it.next () else break
      walk_expr a found false
  | e is Expr::Break { value, .. }                                                    =
    | (*value).as_ref () is Some held = walk_expr held found false
  | e is Expr::For { source, body, .. }                                               =
    walk_expr source found false
    walk_block body found false
  | e is Expr::Loop { body, .. }                                                      = walk_block body found false
  | e is Expr::Case { scrutinee, arms, .. }                                           =
    walk_expr scrutinee found false
    mut it = arms.iter ()
    loop
      Some arm = it.next () else break
      walk_expr (&arm.body) found escaping
  | e is Expr::Lambda { body, .. }                                                    = walk_expr body found false
  | e is Expr::Binding b                                                              =
    walk_expr (&b.value) found false
    | &b.r#otherwise is Some fallback = walk_block fallback found escaping
  | _                                                                                 = ()
  ()
```

`is_method_ref` says whether a callee is a method reference. `root_name` is the binder
an assignment target writes through, and `root_path` the binder and fields of a
receiver. The tests after them cover the join and `binder_of`.

```voltaic
is_method_ref : &Expr -> bool
is_method_ref (Expr::MethodRef { .. }) = true
is_method_ref _ = false

root_name : &Expr -> Option String
root_name (Expr::Ident name) = Some $ name.text.clone ()
root_name (Expr::Field { recv, .. }) = ~root_name recv
root_name (Expr::Index { recv, .. }) = ~root_name recv
root_name (Expr::Paren { inner, .. }) = ~root_name inner
root_name _ = None

root_path : &Expr -> Option (Vec String)
root_path (Expr::Ident name) = Some $ vec! \-> name.text.clone ()
root_path (Expr::Field { recv, name, .. }) =
  mut path = (root_path recv)?
  path.push (name.text.clone ())
  Some path
root_path (Expr::Index { recv, .. }) =
  mut path = (root_path recv)?
  path.push (INDEXED.to_string ())
  Some path
root_path (Expr::Paren { inner, .. }) = ~root_path inner
root_path _ = None

test "a name that is only read wants the cheapest mode"
  demands = [Demand {
    name = "n".to_string (),
    mode = Mode::Shared,
    span = (0, 1),
  }]
  assert_eq! \-> demands[0].mode \-> Mode::Shared

test "join over several demands takes the greatest"
  mut found = Mode::least ()
  mut it = [Mode::Shared, Mode::Unique, Mode::Shared].into_iter ()
  loop
    Some mode = it.next () else break
    found := found.join mode
  assert_eq! \-> found \-> Mode::Unique

test "a demand for a name nobody asked about does not raise the mode"
  demands = [Demand {
    name = "other".to_string (),
    mode = Mode::Owned,
    span = (0, 1),
  }]
  mut found = Mode::least ()
  mut it = demands.into_iter ()
  loop
    Some demand = it.next () else break
    | demand.name == "n" =
      found := found.join demand.mode
  assert_eq! \-> found \-> Mode::Shared

test "a receiver parameter's binder is the name the body uses"
  assert_eq! \-> binder_of "&mut self" \-> "self"
  assert_eq! \-> binder_of "&self" \-> "self"
  assert_eq! \-> binder_of "self" \-> "self"

test "an ordinary parameter is its own binder"
  assert_eq! \-> binder_of "spend" \-> "spend"
  assert_eq! \-> binder_of "&mut cursor" \-> "cursor"
```
