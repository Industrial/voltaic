# Receiver equations

A member can be written outside its type as a receiver equation: `area (s Square) = …`
names the type in a parenthesised pattern on the first parameter and binds the receiver to
`s`. An equation whose name a class requires implements that class for the type, here
`Shape` for `Square`; any other is an inherent method, such as `perimeter`. `Circle`
implements `Shape` with members under its declaration, and both forms lower to the same
`impl` blocks. [Doc 96](<../docs/96 - 98 - Structural Classes.md>) is the design.

```voltaic
data Square
  side f64

data Circle
  radius f64

  Shape
    area : f64
    area = 3.0 * radius * radius

    scaled : f64 -> f64
    scaled k = k * radius

class Shape
  area : &Self -> f64

  describe : &Self -> &'static str
  describe it = "a shape"

  scaled : &Self -> f64 -> f64
```

`Square`'s area is its side squared.

```voltaic
area (s Square) = s.side * s.side
```

`Square`'s `describe` overrides the class's default, and `shadowed` shows that the
receiver's name can be rebound inside the body like any other.

```voltaic
describe (s Square) = "a square"

scaled (s Square) k = k * s.side

pub perimeter (s Square) = 4.0 * s.side

shadowed (s Square) k =
  w = s.side + k
  s = w
  s * 2.0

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
  println! \-> "{(.scaled 3.0 s)}"
  println! \-> "{(.area c)}"
  println! \-> "{(.describe c)}"
  println! \-> "{(.perimeter s)}"
  println! \-> "{(.shadowed 1.0 s)}"
  ()
```
