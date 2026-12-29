# importer

`twice` imports `total` from [`published`](published.vlt.md).

```voltaic
import crate::published::total

pub twice : u64 -> u64
twice n = total $ total n
```
