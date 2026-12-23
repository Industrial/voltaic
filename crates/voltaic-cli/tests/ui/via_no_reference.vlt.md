# A via-derive wrapper that cannot hold a reference

The wrapper is built as `Folded(&self.0)`, which needs a field whose type is the wrapper's
own type parameter. `Folded` holds a `String`.

```voltaic
data Folded String

@derive Debug via Folded
data Name String

main : ()
main =
  n = Name $ String::from "a"
  f = Folded $ String::from "b"
  println! \-> "{n.0} {f.0}"
  ()
```
