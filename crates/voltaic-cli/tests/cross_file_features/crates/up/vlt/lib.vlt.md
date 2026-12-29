# lib

The `up` crate of the cross-file fixture (#530, #523): each feature is declared in one file
and used from another file of this crate, and again from the `down` crate.

```voltaic
pub module shape
pub module square
pub module monad
pub module result_monad
pub module door
pub module wrap
pub module measure
pub module named
pub module uses
```
