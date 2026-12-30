# ensures_strengthened

#155: a postcondition that grows a conjunct promises more to every caller,
so it is not breaking. The version recorded in `before/` promised only `result <= n`.

```voltaic
pub clamp : u64 -> u64 -> u64 where result <= n and result <= limit
clamp n limit =
  | n <= limit = n
  | _          = limit
```
