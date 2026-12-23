# A caller of a sidecar-published function

`quadruple` imports `double` from [`callee`](callee.vlt.md). `sidecar_cache.rs` checks that editing the callee's sidecar invalidates this file's cached compile.

```voltaic
import crate::callee::double

pub quadruple : u64 -> u64
quadruple n = double $ double n
```
