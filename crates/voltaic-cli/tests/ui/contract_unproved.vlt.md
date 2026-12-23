# An unproved postcondition

VLT0803: a postcondition the solver cannot prove at some result, and no `@checked`, is an
error, reported at each such result. Neither row is less than `balance` when `amount` is
0: the first returns `balance - 0`, the second `balance` itself.

```voltaic
withdraw : u64 -> u64 -> u64 where result < balance
withdraw balance amount =
  | amount <= balance = balance - amount
  | _                 = balance

main : ()
main =
  println! \-> "{(withdraw 100 30)}"
  ()
```
