# A caller learns a postcondition

A caller learns a function's postcondition. After `left = withdraw 100 30`, the solver
knows `left <= 100`, with `result` replaced by the binder and `balance` by the argument,
so the call to `spend` is proved. `rest` is the same through names rather than literals,
and `capped` proves its own postcondition from the one `withdraw` gives it.

```voltaic
withdraw : u64 -> u64 -> u64 where result <= balance
withdraw balance amount =
  | amount <= balance = balance - amount
  | _                 = balance

spend : u64 -> u64 -> u64
spend b (n where n <= b) = b - n

capped : u64 -> u64 where result <= 100
capped amount =
  left = withdraw 100 amount
  left

rest : u64 -> u64 -> u64
rest total cost =
  left = withdraw total cost
  spend total left

main : ()
main =
  left = withdraw 100 30
  println! \-> "{(spend 100 left)} {(rest 50 80)} {(capped 30)}"
  ()
```
