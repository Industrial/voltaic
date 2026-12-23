# top

Under `@!voltaic::propagate`, `go` calls `shape` with a borrowed `&a` and `$ &b` and then `risky`, whose `Result` it propagates; both callees come from `sib.vlt.md`, which has no sidecar.

```voltaic
@!voltaic::propagate

import crate::sib::{risky, shape}

go : i32 -> Result i32 String
go n =
  a     = n
  b     = n
  total = shape (&a) $ &b
  r     = risky total
  Ok r

main : ()
main = ()
```
