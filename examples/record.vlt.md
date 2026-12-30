# Record literals

A record is built with labels, `Point x: 10 y: 20`, and `...q` as the last entry takes the
remaining fields from `q`, as Rust's `..q`. A label whose value is a binding of the same
name, `x: x`, reaches Rust as the pun `Point { x, y }`. An update of an existing value
names its type, `Point x: 99 ...p`, since Rust's `Point { x: 99, ..p }` needs the type's
path. The program prints each field, so an update in the wrong order prints the wrong
number. [Doc 18 §2.4](<../docs/18 - Haskell.md>) specifies records.

```voltaic
@derive Debug Clone PartialEq
data Point
  x i32
  y i32

main =
  -- Construction: the constructor, then a label and a value per field.
  p = Point x: 10 y: 20
  print "{p.x}"
  print "{p.y}"

  -- A value that is a binding of the field's name reaches Rust as a pun.
  x = 1
  y = 2
  q = Point x: x y: y
  print "{q.x}"
  print "{q.y}"

  -- Update: the type is named, and `...p` takes the fields not written.
  r = Point x: 99 ...p
  print "{r.x}"
  print "{r.y}"

  -- Doc 03 §9.1's spread entry: `...q` is last, and reaches Rust as `..q`.
  -- `p` was moved into `r` above.
  s = Point y: 7 ...q
  print "{s.x} {s.y}"
```
