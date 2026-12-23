# Adjacent instances

`Square` and `Circle` each get a `Shape` instance, written one directly after the other. `attach.rs` checks the generated Rust is the same as for [`adjacent_receivers`](adjacent_receivers.vlt.md), the receiver spelling of the same program, apart from blank lines.

```voltaic
data Square
  side f64

data Circle
  radius f64

class Shape
  area : &Self -> f64
  sides : &Self -> u32

instance Shape Square
  area it = it.side * it.side

  sides it = 4

instance Shape Circle
  area it = 3.0 * it.radius * it.radius

  sides it = 0

class Describe
  describe : &Self -> String

instance Describe u8
  describe it = format! \-> "byte {it}"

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
