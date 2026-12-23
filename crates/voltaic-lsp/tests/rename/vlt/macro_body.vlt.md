# Rename of a name used in a macro body

`paired` builds a vector with `vec!`, so `n` is also written where Lattice does not follow names. `rename_refusals.rs` renames `n` and checks the refusal `VLT0716` in `macro_body.stderr`.

```voltaic
paired : u64 -> Vec u64
paired n = vec![n, n]
```
