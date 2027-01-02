# Written instances

`Shape` instances for `Square` and `Circle`, written out as class blocks. `attach.rs` compares the Rust generated from it with [`receivers`](receivers.vlt.md), which spells the same program as receiver equations. An inherent block has no header in 4.0, so `Square`'s own members are equations in both.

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

Shape Square
  -- The square's area.
  area it = it.side * it.side

  describe it = "a square"

  scaled it k = k * it.side

Shape Circle
  area it = 3.0 * it.radius * it.radius

  scaled it k = k * it.radius

pub perimeter (it Square) = 4.0 * it.side

shadowed (it Square) k =
  w = it.side + k
  s = w
  s * 2.0

main =
  s = Square side: 2.0
  c = Circle radius: 1.0
  print "{(.area s)}"
  print "{(.describe s)}"
  print "{(.scaled 3.0 s)}"
  print "{(.area c)}"
  print "{(.describe c)}"
  print "{(.perimeter s)}"
  print "{(.shadowed 1.0 s)}"
```
