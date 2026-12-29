# shapes

`area` calls `double`, which `refactor.rs` moves to [`sizes`](sizes.vlt.md); `area` then imports it from there.

```voltaic
pub(crate) double : u64 -> u64
double n = n * 2

pub area : u64 -> u64 -> u64
area w h = double w * h
```
