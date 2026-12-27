# A module-scope value of an interior-mutable type

VLT0150 (#521, doc 141 §5.7): `COUNT` holds a `Cell`, and a `const` is copied fresh at
every use, so a `set` through one use would be lost before the next. It is never made
`const`, and neither is `HELD`, a `data` of this file holding one.

```voltaic
import std::cell::Cell

data Held
  = Held (Cell u32)

COUNT : Cell u32 = Cell::new 0
HELD : Held = Held (Cell::new 1)

main =
  COUNT.set 1
  print "{(COUNT.get ())}"
```
