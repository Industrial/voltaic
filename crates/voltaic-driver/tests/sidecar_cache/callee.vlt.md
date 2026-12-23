# A callee with a sidecar

`double`, published through its sidecar. `sidecar_cache.rs` edits the sidecar and checks that [`caller`](caller.vlt.md)'s cached compile is invalidated while the callee's is not.

```voltaic
pub double : u64 -> u64
double n = n * 2
```
