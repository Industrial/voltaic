# Members through receivers

The receiver spelling of [`members_instances`](members_instances.vlt.md). `attach.rs` checks both generate the same Rust.

```voltaic
data Square
  side f64

data Reader
  src &'a str
  pos usize

class Sided
  const SIDES : u32

class Container
  type Item
  type Pair<T>

  first : &Self -> Self::Item

SIDES Square = 4

type Item Square = f64
type Pair<T> Square = (T, T)

first (s Square) = s.side
```

How many corners a square has.

```voltaic
@doc alias "vertices"
pub const CORNERS Square : u32 = 4

Reader::over : &'a str -> Self
Reader::over src = Reader {
  src,
  pos = 1,
}

rest (r Reader<'a>) = r.src.len () - r.pos

pub Square::unit : Self
Square::unit = Square {
  side = 1.0,
}

main : ()
main =
  s = Square {
    side = 2.0,
  }
  r = Reader::over "abc"
  println! \-> "{(.first (Square::unit ()))}"
  println! \-> "{Square::SIDES}"
  println! \-> "{(.first s)}"
  println! \-> "{Square::CORNERS}"
  println! \-> "{(.rest r)}"
  ()
```
