# Visibility

A declaration is private unless marked. `pub`, `pub(crate)` and `pub(in path)` are Rust's
markers and go before the declaration, and a field can carry its own. The program compiles
and runs; a marker emitted in the wrong place is a rustc error.
[Doc 03 §9.6](<../docs/03 - Voltaic Surface Design.md>) is the design.

`Point` makes `x` public and leaves `y` private.

```voltaic
@derive Debug
pub data Point
  pub x f64
  y     f64
```

A tuple field takes its marker inside parentheses, and a parenthesised field type is
emitted without the parentheses rustc would warn about.

```voltaic
@repr transparent
pub data Qid (pub u64)

@repr transparent
pub data Label (Box<str>)

pub(crate) type Depth = f64
```

The marker belongs to the declaration, so it goes on the signature line and the equations
carry none.

```voltaic
pub(crate) area : &Point -> Depth
area p = p.x * p.y
```

No marker is private.

```voltaic
double : Depth -> Depth
double d = d * 2.0

main =
  p = Point x: 3.0 y: 4.0
  print "{p.x}"
  print "{(area p)}"
  print "{(double (area p))}"
  q = Qid 7
  l = Label $ Box.from "seven"
  print "{q.0} {l.0}"
```
