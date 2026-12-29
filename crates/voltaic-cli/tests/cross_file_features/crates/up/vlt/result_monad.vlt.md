# result_monad

A constructor-class instance away from its class: `Monad (Result e)` is a top-level class
block, `instance` with the word deleted, in a file that does not declare `Monad`. The
template `both` is copied here at `Result`.

```voltaic
import crate::monad::{Monad, both}

@voltaic::lowering closure
Monad (Result e)
  pure a = Ok a

  bind m f = m.and_then f

pub checked : Result u8 String -> Result u8 String -> Result (u8, u8) String
checked x y = both x y
```
