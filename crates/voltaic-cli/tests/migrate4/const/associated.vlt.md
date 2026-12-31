# Visibility, associated constants and raw borrows

`pub(crate) const LIMIT` keeps its visibility and loses the keyword (#521). `Square` fills
`Shape`'s associated constant with `const SIDES Square : u32 = 4`, which becomes
`SIDES Square = 4`, its type the class's. The class's requirement `const SIDES : u32` and
the inherent `const CORNERS Square : u32 = 4` keep theirs: unmarked, the first would be a
method and the second would have no type. `&raw const n` in a body is a raw borrow, and the
rewrite never reads it.

```voltaic
class Shape
  const SIDES : u32

  area : &Self -> f64

data Square
  side f64

  Shape
    area : f64
    area = side * side

const SIDES Square : u32 = 4

pub const CORNERS Square : u32 = 4

pub(crate) const LIMIT : u32 = 3

read_back : u64 -> u64
read_back n =
  p = &raw const n
  v = rust
    unsafe { *p }
  v

main =
  s = Square side: 2.0
  print "{(.area s)} {(Square.SIDES)} {LIMIT} {(Square.CORNERS)} {(read_back 7)}"
```
