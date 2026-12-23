# receiver_patterns

A function whose first parameter is written as a pattern, `area (s Square) = ...`, becomes the `Shape` class's member for `Square`; `Circle` gets its members from the `Shape` block under its `data`. `describe` has a default in the class and `Square` overrides it, `Circle` does not. `perimeter` is a public receiver function with no class behind it, and `shadowed` rebinds its receiver inside the body. `main` calls each through `.name`, receiver last.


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

-- The square's area.
area (s Square) = s.side * s.side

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
