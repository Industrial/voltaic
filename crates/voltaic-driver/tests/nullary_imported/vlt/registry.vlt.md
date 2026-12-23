# A nullary binding and a function

`modules` takes no arguments and `twice` takes one. [`caller`](caller.vlt.md) imports both, and `nullary_imported.rs` checks how.

```voltaic
pub modules : u8
modules = 3

pub twice : u8 -> u8
twice n = n * 2
```
