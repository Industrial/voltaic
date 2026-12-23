# A postcondition

A postcondition is a refinement on the result type, naming the result `result`. The solver
proves it at every result of the function, from what is known there: in the first row
`amount <= balance`, and that `amount`, a `u64` the function never changes, is not
negative. Proved, it is erased like any refinement, so the generated Rust holds no check.

```voltaic
withdraw : u64 -> u64 -> u64 where result <= balance
withdraw balance amount =
  | amount <= balance = balance - amount
  | _                 = balance

main : ()
main =
  println! \-> "{(withdraw 100 30)} {(withdraw 10 30)}"
  ()
```
