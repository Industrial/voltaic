# A `do` row with no value

Every row of a `do` block before the last is bound through the instance's bind, which
needs a value to bind. A row that is a printing or asserting macro, or an empty block,
has none. `unit_rows` finds such rows and refuses each with the explanation, and
`unit_name` and `unit_block` recognise them. [doc 103, Specialised Classes](<../../../docs/103 - 105 - Specialised Classes.md>) is the design.

```voltaic
@!voltaic::propagate

import voltaic_ast.Block

pub has_no_value : &str -> bool
has_no_value name = (voltaic_ast.std_macro name).is_some_and (row -> row.unit)

pub unit_rows : &Block -> Vec Unresolved
unit_rows body =
  found = Vec.new!
  rows  = voltaic_emit.sequenced body
  n     = rows.stmts.len!
  at    = 0
  loop
    | not (at + 1 < n) =
      break

    | &rows.stmts[at].expr is Expr.Await { pattern = None, value, .. } and unit_name value is Some shown = found.push (Unresolved
      name: shown.clone!
      shown: format "this row is {shown}, which has no value, and every row of a `do` before the last is bound through the instance's bind, which needs one"
      span: value.span!
      code: Code.LoweringShape
      related: Vec.new!)
    at += 1
  found

unit_name : &Expr -> Option String
unit_name e =
  | e is Expr.MacroCall { name, .. } or Expr.MacroVerbatim { name, .. }                                      =
    bare = name.trim_end_matches '!'
    | has_no_value bare =
      return Some $ format "`{bare}!`"
    None
  | e is Expr.Unit { .. }                                                                                    = Some $ "`()`".to_string!
  | e is Expr.If { then_block, r#otherwise = Some other, .. } and unit_block then_block and unit_block other = Some $ "an `if` whose branches have no value".to_string!
  | _                                                                                                        = None

unit_block : &Block -> bool
unit_block body =
  | body.stmts.last! is Some last = (unit_name $ &last.expr).is_some! or last.expr.is_statement_form!
  | body.stmts.last! is None      = true

test "the printing and asserting macros are the unit ones this knows"
  assert $ has_no_value "println"
  assert $ not has_no_value "vec"
```
