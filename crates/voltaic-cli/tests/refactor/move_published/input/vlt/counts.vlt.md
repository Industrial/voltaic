# counts

`total` is published and is this module's only definition, so moving it to [`sums`](sums.vlt.md) empties the code block, which goes with it, and changes the published path: a major bump.

```voltaic
pub total : u64 -> u64
total n = n + 1
```
