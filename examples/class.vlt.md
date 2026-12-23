# Classes

`class` is Rust's `trait`. A type implements one by listing the class under its `data`
declaration with the members' equations, and the program prints from each, so a receiver
derived wrongly fails to compile and a default method that did not reach the trait prints
the wrong word. [Doc 96](<../docs/96 - 98 - Structural Classes.md>) is the design.

```voltaic
data Square
  side f64

  pub perimeter : f64
  perimeter = 4.0 * side

  Shape
    area : f64
    area = side * side

    describe : &Self -> &'static str
    describe = "a square"

  Container
    first : &Self -> Self::Item
    first = side

data Circle
  radius f64

  Shape
    area : f64
    area = 3.0 * radius * radius
```

A superclass becomes a supertrait bound, and `Self` in a signature's first position marks
the receiver. The class names no variable for the implementing type; that is `Self`.

```voltaic
class Shape
  -- A comment above an associated constant reaches the trait.
  const SIDES : u32

  area : &Self -> f64

  -- A default method, which is an ordinary equation: anything a function's
  -- body can be, this can be.
  describe : &Self -> &'static str
  describe it = "a shape"

const SIDES Square : u32 = 4
```

`Circle` writes no `describe`, so it uses the class's default.

```voltaic
const SIDES Circle : u32 = 0
```

A class can leave a type for its instances to choose, and a type chooses it with
`type Name Square = <a Rust type>`, written as Rust. A generic associated type carries its
parameters as Rust spells them.

```voltaic
class Container
  -- | What the container holds.
  type Item

  type Pair<T>

  first : &Self -> Self::Item
```

A square holds its side.

```voltaic
type Item Square = f64
type Pair<T> Square = (T, T)
```

How many corners a square has. A member no class requires goes to the inherent `impl`,
and keeps its `pub` and its attributes.

```voltaic
@doc alias "vertices"
pub const CORNERS Square : u32 = 4
```

A trait named by path needs no import.

```voltaic
instance std::fmt::Display Square
  fmt : &Self -> &mut std::fmt::Formatter<'_> -> std::fmt::Result
  fmt it f = write! \-> f \-> "square of {it.side}"

main : ()
main =
  s = Square {
    side = 2.0,
  }
  c = Circle {
    radius = 1.0,
  }
  println! \-> "{(.area s)}"
  println! \-> "{(.describe s)}"
  println! \-> "{(.perimeter s)}"
  println! \-> "{(.first s)}"
  println! \-> "{(.area c)}"
  println! \-> "{(.describe c)}"
  -- An associated constant, reached through the type. A tight `::` is a path
  -- (doc 18 §5.2), so this needs nothing new.
  println! \-> "{Square::SIDES}"
  println! \-> "{Circle::SIDES}"
  println! \-> "{s}"
  println! \-> "{Square::CORNERS}"
  ()
```
