# Written instances

`Shape` instances for `Square` and `Circle`, written out. `attach.rs` compares the Rust generated from it with [`receivers`](receivers.vlt.md), which spells the same program as receiver equations.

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

instance Shape Square
  -- The square's area.
  area it = it.side * it.side

  describe it = "a square"

  scaled it k = k * it.side

instance Shape Circle
  area it = 3.0 * it.radius * it.radius

  scaled it k = k * it.radius

instance Square
  pub perimeter it = 4.0 * it.side

  shadowed it k =
    w = it.side + k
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
