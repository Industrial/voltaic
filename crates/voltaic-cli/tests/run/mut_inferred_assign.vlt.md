# mut_inferred_assign

#518, run (doc 141 §4.2 source 1). `:=` against a binding written without `mut`.

Until #518 this was `tests/check/immutable_assignment.vlt.md`, and its point was that
Voltaic never adds a `mut`: rustc answered `E0384`, mapped back onto the `.vlt`.
*Corrected 2026-12-24:* `mut` is now inferred from use, so the assignment is the mutating
use that makes the binding `let mut`, and the program runs. The assignment stays `:=`
until #511 respells it.

```voltaic
main =
  total = 1
  print "{total}"
  total := 2
  print "{total}"
```
