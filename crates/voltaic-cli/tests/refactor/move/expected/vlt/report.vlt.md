# report

`summary` imports `area` and `double` on one line; after the move, `double` comes from [`sizes`](sizes.vlt.md) on a line of its own.

```voltaic
import crate::shapes::area
import crate::sizes::double

pub summary : u64 -> u64
summary n = area n n + double n
```
