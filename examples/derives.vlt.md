# Computed derives

`Debug`, `Clone`, `Copy`, `PartialEq`, `Eq`, `PartialOrd`, `Ord` and `Hash` are derived
for every `data` whose fields all support them, so a derive list is never written for
them. Each declaration below gets the intersection of what its fields support.
[Doc 86 §4.3](<../docs/86 - Voltaic 2.md>) is the design.

`Point`'s fields are `u64`, which supports all eight.

```voltaic
data Point
  x u64
  y u64
```

`String` has no `Copy`, so `Named` gets the other seven.

```voltaic
data Named
  label String
```

An `f64` has no `Eq`, `Ord` or `Hash`, so `Scaled` gets five.

```voltaic
data Scaled
  ratio f64
```

`!Copy` opts out by name, where moving is the contract. Every field is `Copy`, so without
it `Token` would have all eight.

```voltaic
data !Copy Token
  kind u64
```

`PathBuf` is a type the compiler has no table for, so nothing is computed and the derive
list is written. Deriving a trait a field lacks would be a compile error, so an unknown
type yields the empty set.

```voltaic
@derive Debug Clone
data Rooted
  at std::path::PathBuf
```

A written `@derive` says what the declaration derives, so nothing is computed on top;
computing more would be rustc's `E0119`, conflicting implementations.

```voltaic
@derive Debug Clone
data Tagged
  id u64

main : ()
main =
  p = Point {
    x = 1,
    y = 2,
  }
  n = Named {
    label = String::from "ab",
  }
  s = Scaled {
    ratio = 0.5,
  }
  t = Token {
    kind = 7,
  }
  r = Rooted {
    at = std::path::PathBuf::from "/tmp",
  }
  g = Tagged {
    id = 3,
  }
  println! \-> "{p.x} {(.clone (&p)).y}"
  println! \-> "{n.label} {s.ratio} {t.kind}"
  println! \-> "{(.is_absolute (&r.at))} {g.id}"
  println! \-> "{(p == Point { x = 1, y = 2 })}"
  ()
```
