# Receiver equations

`area` as a receiver equation on `Square` and `Circle`, with the `Shape` class beside them. `attach.rs` checks `attach` turns each into an instance of the class, and that the result equals [`instances`](instances.vlt.md).

```voltaic
data Square
  side f64

data Circle
  radius f64

class Shape
  area : &Self -> f64

  describe : &Self -> &'static str
  describe it = "a shape"

  scaled : &Self -> f64 -> f64

-- The square's area.
area (s Square) = s.side * s.side

describe (s Square) = "a square"

scaled (s Square) k = k * s.side

area (c Circle) = 3.0 * c.radius * c.radius

scaled (it Circle) k = k * it.radius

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
