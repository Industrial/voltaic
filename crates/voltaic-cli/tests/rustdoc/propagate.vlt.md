# propagate

Implicit propagation into a Rust dependency. `probe::classify` and `checked` return a `Result`, which only the dependency's sidecar says: with it in the cache each call gets its `?`, and without it neither does, because nothing says they can fail. `probe::parse` returns an `Option`, which this `Result` function does not carry, so it is left as the value it is. See [doc 95 §1.3](<../../../../docs/94 - 96 - Mode Inference.md>).

```voltaic
@!voltaic::propagate

import probe::{ProbeError, checked}

sized : u8 -> Result u8 probe::Shape
sized n =
  kind = probe::classify n
  Ok $ kind + 1

named : u8 -> Result u8 ProbeError
named n =
  m = checked n
  Ok $ m + 1

read : &str -> Result bool ProbeError
read text = Ok $ (probe::parse text).is_some ()
```
