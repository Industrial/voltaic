# shapes

`double` calls `step`, which is private to this module. Moving `double` to [`sizes`](sizes.vlt.md) would have it import `step` from here, which rustc refuses, so `refactor.rs` expects the move refused and nothing written.

```voltaic
step : u64 -> u64
step n = n + n

pub(crate) double : u64 -> u64
double n = step n
```
