# sizes

`grow` imports `double` from [`shapes`](shapes.vlt.md); once `double` lives here, the import goes.

```voltaic
pub grow : u64 -> u64
grow n = double n + 1

pub(crate) double : u64 -> u64
double n = n * 2
```
