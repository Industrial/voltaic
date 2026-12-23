# Rename to a name already in scope

`count` calls `total`. `rename_refusals.rs` renames `total` to `count`, which is already in scope, and checks the refusal in `in_scope.stderr`.

```voltaic
total : u64 -> u64
total n = n + 1

count : u64 -> u64
count n = total n
```
