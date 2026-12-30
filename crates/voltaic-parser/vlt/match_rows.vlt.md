# Rows that become a `match`

A guard ladder whose rows all test the same scrutinee with a pattern, as in
`| x is Some n = …` then `| x is None = …`, is emitted as one Rust `match`, so rustc checks
it for exhaustiveness. `one_scrutinee` decides that from the token text of each row's
scrutinee, allowing a last row with no condition.

```voltaic
import voltaic_ast.{Block, CaseArm, Condition, ConditionOperand, Expr, Pattern}
import voltaic_lexer.{TokenKind, Trivia}

import crate.block.settle_arm

pub(crate) one_scrutinee : &[Option (Vec TokenKind)] -> &[(Option Condition, Block, usize, Vec Trivia)] -> bool
one_scrutinee heads rows = 'done
  n = rows.len!
  | n < 2 = false
  | _     =
    | &heads[0] is Some first =
      it = (1..n).into_iter!
      loop
        Some at = it.next! else break
        | at + 1 == n and rows[at].0.is_none!                                                     = ()
        | not heads[at].as_ref!.is_some_and (head -> same_kinds head.as_slice! $ first.as_slice!) =
          break 'done false
      true
    | _                       = false

same_kinds : &[TokenKind] -> &[TokenKind] -> bool
same_kinds a b =
  | a.len! != b.len! = false
  | _                = (0..a.len!).all (i -> same_kind (&a[i]) $ &b[i])

same_kind : &TokenKind -> &TokenKind -> bool
same_kind a b =
  | a is TokenKind.Str { raw = x, .. } and b is TokenKind.Str { raw = y, .. } = x == y
  | _                                                                         = a == b
```

`match_rows` builds the `case` expression: the first row's scrutinee, and one arm per row
with its pattern, the rest of its condition as the arm's guard, and its body.

```voltaic
pub(crate) match_rows : Vec (Option Condition, Block, usize, Vec Trivia) -> usize -> Expr
match_rows rows end =
  start = rows[0].2
  scrutinee : Option Expr = None
  mut arms = Vec.new!
  it = rows.into_iter!
  loop
    Some row = it.next! else break
    at        = row.2
    body_span = row.1.span
    tested =
      | row.0 is Some cond =
        mut operands = cond.operands
        first        = operands.remove 0
        ConditionOperand::Pattern {
          pattern,
          source,
        } = first else unreachable "a folded row opens on a pattern test"
        | scrutinee.is_none! =
          scrutinee = Some source
        arm_guard =
          | operands.is_empty! = None
          | _                  = Some $ Condition operands: operands
        (pattern, arm_guard)
      | _                  = (Pattern.Wildcard (at, at + 1), None)
    written = Expr.Block label: None body: row.1 span: body_span
    settled = settle_arm written None
    arms.push (CaseArm
      pattern: tested.0
      ty: None
      r#guard: tested.1
      body: settled.0
      span: (at, body_span.1)
      leading: row.3
      trailing: settled.1)
  Expr.Case
    scrutinee: Box.new $ scrutinee.expect "the first row of a folded ladder tests a pattern"
    arms: arms
    span: (start, end)
```
