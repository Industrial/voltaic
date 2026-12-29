# importer

`twice` imports `total` from [`published`](published.vlt.md).

```voltaic
import crate::published::sum

pub twice : u64 -> u64
twice n = sum $ sum n
```
