# Members through instances

A class whose members are read through written instances on `Square` and a lifetime-carrying `Reader`. `attach.rs` compares its Rust with [`members_receivers`](members_receivers.vlt.md).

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

instance Sided Square
  const SIDES : u32 = 4

instance Container Square
  type Item = f64
  type Pair<T> = (T, T)

  first it = it.side

instance Square
  -- | How many corners a square has.
  @doc alias "vertices"
  pub const CORNERS : u32 = 4

  pub unit : Self
  unit = Square {
    side = 1.0,
  }

instance (Reader 'a)
  over : &'a str -> Self
  over src = Reader {
    src,
    pos = 1,
  }

  rest it = it.src.len () - it.pos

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
