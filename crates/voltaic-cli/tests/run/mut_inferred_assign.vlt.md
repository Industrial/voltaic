# mut_inferred_assign

#518, run (doc 141 §4.2 source 1). An assignment to a binding written without `mut`.

Until #518 this was `tests/check/immutable_assignment.vlt.md`, and its point was that
Voltaic never adds a `mut`: rustc answered `E0384`, mapped back onto the `.vlt`.
*Corrected 2026-12-24:* `mut` is now inferred from use, so the assignment is the mutating
use that makes the binding `let mut`, and the program runs. Since #511 it is an `=` in the
guard's block: from an inner scope `=` assigns the binding in scope, and at the same depth
it would bind a new one.

```voltaic
main =
  total = 1
  print "{total}"
  | total == 1 =
    total = 2
  print "{total}"
```
