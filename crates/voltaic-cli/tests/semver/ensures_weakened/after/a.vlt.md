# ensures_weakened

#155: a postcondition that loses a conjunct promises less to every caller,
so it is breaking. The version recorded in `before/` promised `result <= limit` too.

```voltaic
pub clamp : u64 -> u64 -> u64 where result <= n
clamp n limit =
  | n <= limit = n
  | _          = limit
```
