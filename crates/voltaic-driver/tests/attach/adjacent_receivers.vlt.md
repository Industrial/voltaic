# Adjacent receiver equations

The receiver spelling of [`adjacent_instances`](adjacent_instances.vlt.md): `area` written as a receiver equation on each type, with nothing between them. `attach.rs` checks that `attach` gives each type the same instance head as the written instances.

```voltaic
data Square
  side f64

data Circle
  radius f64

class Shape
  area : &Self -> f64
  sides : &Self -> u32

area (it Square) = it.side * it.side
area (it Circle) = 3.0 * it.radius * it.radius

sides (it Circle) = 0
sides (it Square) = 4

class Describe
  describe : &Self -> String

describe (it u8) = format! \-> "byte {it}"

main : ()
main =
  s = Square {
    side = 2.0,
  }
  c = Circle {
    radius = 1.0,
  }
  println! \-> "{(.area s)} {(.area c)} {(.sides s)} {(.sides c)}"
  println! \-> "{(.describe 7u8)}"
  ()
```
