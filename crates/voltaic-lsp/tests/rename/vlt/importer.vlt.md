# Rename of an imported name

`twice` imports `total` from its sibling [`published`](published.vlt.md). It has no rename expectation of its own: it is the importing file that makes a rename of `total` in `published` refuse.

```voltaic
import crate::published::total

pub twice : u64 -> u64
twice n = total $ total n
```
