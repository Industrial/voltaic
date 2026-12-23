# ensures_weakened

#155: a postcondition that loses a conjunct promises less to every caller,
so it is breaking. `ensures_weakened.before` promised `result <= limit` too.

```voltaic
pub clamp : u64 -> u64 -> u64 where result <= n
clamp n limit =
  | n <= limit = n
  | _          = limit
```
