# prelude_user

Industrial/voltaic#850: `both` is a template over the prelude's `Monad`,
published by `prelude_home.vlt` beside this file. Its copies at `Option`
and `Result` are written here, and the import of the erased template is
dropped from the Rust.

```voltaic
import crate::prelude_home::both

pub paired : Option u8 -> Option char -> Option (u8, char)
paired x y = both x y

pub named : Result u8 String -> Result char String -> Result (u8, char) String
named x y = both x y
```
