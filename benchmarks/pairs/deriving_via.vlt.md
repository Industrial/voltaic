# A via-derive

A via-derive is a delegating impl. `Ord` through `Reverse` builds the wrapper around a
reference to the field, and the `.rs` half writes the reversed comparison by hand;
`beats_ten` compiles to the same optimised IR.

```voltaic
import std::cmp::Reverse

@derive PartialEq Eq PartialOrd Ord via Reverse
data Score u32

beats_ten : Score -> bool
beats_ten a = a < Score 10
```
