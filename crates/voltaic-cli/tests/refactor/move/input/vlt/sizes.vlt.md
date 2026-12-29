# sizes

`grow` imports `double` from [`shapes`](shapes.vlt.md); once `double` lives here, the import goes.

```voltaic
import crate::shapes::double

pub grow : u64 -> u64
grow n = double n + 1
```
