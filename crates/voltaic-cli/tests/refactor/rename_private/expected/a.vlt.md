# a

A private `step` that `refactor.rs` renames to `bump`.

```voltaic
pub twice : u64 -> u64
twice n = bump $ bump n

bump : u64 -> u64
bump n = n + 1
```
