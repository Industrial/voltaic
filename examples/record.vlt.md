# Record literals

A record is built with `Point { x = 10, y = 20 }`, a bare field name puns a binding of the
same name, `p { x = 99 }` updates a copy of `p`, and `...q` as the last entry takes the
remaining fields from `q`, as Rust's `..q`. An update lowers to a block, since Rust's
`Point { x: 99, ..p }` needs the type's name and the source gives only the value's. The
program prints each field, so an update in the wrong order prints the wrong number.
[Doc 18 §2.4](<../docs/18 - Haskell.md>) specifies records.

```voltaic
@derive Debug Clone PartialEq
data Point
  x i32
  y i32

main : ()
main =
  -- Construction. `=` for a value, against `::` for a type.
  p = Point {
    x = 10,
    y = 20,
  }
  println! \-> "{p.x}"
  println! \-> "{p.y}"

  -- Punning, in the direction Haskell had it first.
  x = 1
  y = 2
  q = Point {
    x,
    y,
  }
  println! \-> "{q.x}"
  println! \-> "{q.y}"

  -- Update. One of doc 18 §6's disclosed lowerings: a block, because Rust's
  -- own `Point { x: 99, ..p }` needs the type's path and the source gives
  -- only the value's name.
  r = p {
    x = 99,
  }
  println! \-> "{r.x}"
  println! \-> "{r.y}"

  -- Doc 03 §9.1's spread entry, when the source does name the type: `...q`
  -- is last, and reaches Rust as `..q`. `p` was moved into `r` above.
  s = Point {
    y = 7,
    ...q
  }
  println! \-> "{s.x} {s.y}"
  ()
```
