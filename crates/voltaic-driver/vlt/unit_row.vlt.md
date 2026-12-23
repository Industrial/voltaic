# A `do` row with no value

Every row of a `do` block before the last is bound through the instance's bind, which
needs a value to bind. A row that is a printing or asserting macro, or an empty block,
has none. `unit_rows` finds such rows and refuses each with the explanation, and
`unit_name` and `unit_block` recognise them. [doc 103, Specialised Classes](<../../../docs/103 - 105 - Specialised Classes.md>) is the design.

```voltaic
import voltaic_ast::Block

pub const UNIT_MACROS : &[&str] = &["print", "println", "eprint", "eprintln", "assert", "assert_eq", "assert_ne", "debug_assert", "debug_assert_eq", "debug_assert_ne"]

pub unit_rows : &Block -> Vec Unresolved
unit_rows body =
  mut found = Vec::new ()
  rows      = voltaic_emit::sequenced body
  n         = rows.stmts.len ()
  mut at    = 0
  loop
    | !(at + 1 < n) =
      break

    | &rows.stmts[at].expr is Expr::Await { pattern = None, value, .. } && unit_name value is Some shown = found.push (Unresolved {
      name = shown.clone (),
      shown = format! \-> "this row is {shown}, which has no value, and every row of a `do` before the last is bound through the instance's bind, which needs one",
      span = value.span (),
      code = Code::LoweringShape,
      related = Vec::new (),
    })
    at += 1
  found

unit_name : &Expr -> Option String
unit_name e =
  | e is Expr::MacroCall { name, .. } or Expr::MacroVerbatim { name, .. }                                   =
    bare = name.trim_end_matches '!'
    | UNIT_MACROS.contains (&bare) =
      return Some $ format! \-> "`{bare}!`"
    None
  | e is Expr::Unit { .. }                                                                                  = Some $ "`()`".to_string ()
  | e is Expr::If { then_block, r#otherwise = Some other, .. } && unit_block then_block && unit_block other = Some $ "an `if` whose branches have no value".to_string ()
  | _                                                                                                       = None

unit_block : &Block -> bool
unit_block body =
  | body.stmts.last () is Some last = (unit_name $ &last.expr).is_some () || last.expr.is_statement_form ()
  | body.stmts.last () is None      = true

test "the printing and asserting macros are the unit ones this knows"
  assert! \-> UNIT_MACROS.contains (&"println")
  assert! \-> !UNIT_MACROS.contains (&"vec")
```
