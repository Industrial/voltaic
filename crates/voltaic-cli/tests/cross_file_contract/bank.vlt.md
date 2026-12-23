# bank

`withdraw` publishes a postcondition, `where result <= balance`: it subtracts when the amount fits and returns the balance unchanged otherwise.

```voltaic
pub withdraw : u64 -> u64 -> u64 where result <= balance
withdraw balance amount =
  | amount <= balance = balance - amount
  | _                 = balance
```
