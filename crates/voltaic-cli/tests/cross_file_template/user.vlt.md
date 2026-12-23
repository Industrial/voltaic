# user

Doc 103 §6.6: `both` is a template published by `monad.vlt` beside this
file. Its copy at `Option` is written here, in the caller, and the import
of the erased template is dropped from the Rust.

```voltaic
import crate::monad::both

pub paired : Option u8 -> Option char -> Option (u8, char)
paired x y = both x y
```
