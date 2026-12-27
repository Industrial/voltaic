# A local named like a module the file imports

The manual case of `migrate4/dotted`: `fmt` is a local and also the module
`import std::fmt::{self}` brings in. Respelled, `fmt::Error` would be `fmt.Error`, whose
head is the local, so the rewrite refuses the file with `VLT0502` and leaves it as it is.

```voltaic
import std::fmt::{self}

main : ()
main =
  fmt = 2
  e   = fmt::Error
  print "{fmt} {e | ?}"
  ()
```
