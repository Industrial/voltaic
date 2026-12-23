# lib

The `alpha` crate of the workspace that `voltaic check` runs `cargo check` over: one public function, `double`, which `beta` imports.

```voltaic
pub double : i32 -> i32
double n = n * 2
```
