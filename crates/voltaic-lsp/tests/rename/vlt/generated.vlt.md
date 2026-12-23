# Rename to a generated name

A function `total`. `rename_refusals.rs` renames it to a `__vlt_` name, which the compiler reserves, and checks the refusal in `generated.stderr`.

```voltaic
total : u64 -> u64
total n = n + 1
```
