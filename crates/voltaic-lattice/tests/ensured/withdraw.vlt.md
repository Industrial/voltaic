# Withdraw

A program for `ensured.rs`, which solves it with Lattice and checks the case its name gives: withdraw. The test concerns how an ensured postcondition reaches the solver.

```voltaic
withdraw : u64 -> u64 -> u64 where result <= balance
withdraw balance amount =
  | amount <= balance = balance - amount
  | _                 = balance

rest : u64 -> u64 -> u64
rest total cost =
  left  = withdraw total cost
  above = withdraw (total + 1) cost
  total - left
```
