# user

Doc 103 §6.6: `both` is a template of crate `monads`. Its copy at `Option`
is written here, in the caller, from `monad.vlt.sig`'s published section,
and the import of the erased template is dropped from the Rust.

```voltaic
import monads::monad::both

pub paired : Option u8 -> Option char -> Option (u8, char)
paired x y = both x y
```
