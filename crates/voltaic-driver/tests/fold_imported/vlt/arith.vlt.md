# A callee to fold

`sum3` adds three numbers. `fold_imported.rs` compiles [`caller`](caller.vlt.md) against its sidecar and checks that a call with constant arguments folds.

```voltaic
pub sum3 : u64 -> u64 -> u64 -> u64
sum3 a b c = a + b + c
```
