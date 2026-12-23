# A caller of an imported function

`total` calls `sum3` with constant arguments. `fold_imported.rs` checks the generated Rust has the folded value.

```voltaic
import crate::arith::sum3

pub total : u64 -> u64
total n = sum3 n 1 $ n * 2
```
