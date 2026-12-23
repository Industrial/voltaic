# A postcondition a caller cannot learn

VLT0803: a caller learns a postcondition only when every argument it names is a name or a
literal. `total + 1` is neither, so `left <= total + 1` is not added, and the call to
`spend` is not established.

```voltaic
withdraw : u64 -> u64 -> u64 where result <= balance
withdraw balance amount =
  | amount <= balance = balance - amount
  | _                 = balance

spend : u64 -> u64 -> u64
spend b (n where n <= b) = b - n

rest : u64 -> u64 -> u64
rest total cost =
  left = withdraw (total + 1) cost
  spend (total + 1) left

main : ()
main =
  println! \-> "{(rest 50 80)}"
  ()
```
