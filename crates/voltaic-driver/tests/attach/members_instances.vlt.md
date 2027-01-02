# Members through instances

A class whose members are read through class blocks on `Square`, beside inherent members of `Square` and a lifetime-carrying `Reader`. `attach.rs` compares its Rust with [`members_receivers`](members_receivers.vlt.md), which writes the class's members as equations too. An inherent block has no header in 4.0, so the inherent members are equations in both.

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

  first : &Self -> Self.Item

Sided Square
  const SIDES : u32 = 4

Container Square
  type Item = f64
  type Pair<T> = (T, T)

  first it = it.side

-- | How many corners a square has.
@doc alias "vertices"
pub const CORNERS Square : u32 = 4

pub Square.unit : Self
Square.unit = Square side: 1.0

Reader.over : &'a str -> Self
Reader.over src = Reader src: src pos: 1

rest (it Reader<'a>) = it.src.len! - it.pos

main =
  s = Square side: 2.0
  r = Reader.over "abc"
  print "{(.first (Square.unit!))}"
  print "{Square.SIDES}"
  print "{(.first s)}"
  print "{Square.CORNERS}"
  print "{(.rest r)}"
```
