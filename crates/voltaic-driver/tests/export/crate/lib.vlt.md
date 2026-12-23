# A root with a module

The root of a two-file crate that declares the module `other` and exports nothing itself. `export.rs` pairs it with [`other`](other.vlt.md).

```voltaic
module other

pub kept : u32 -> u32
kept n = n
```
