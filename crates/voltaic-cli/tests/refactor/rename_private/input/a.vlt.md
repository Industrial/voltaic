# a

A private `step` that `refactor.rs` renames to `bump`.

```voltaic
pub twice : u64 -> u64
twice n = step $ step n

step : u64 -> u64
step n = n + 1
```
