# A document with every kind of definition

A `data` with fields, an inherent method and a class instance, a `class`, and a function using them. `navigate.rs` opens it for completion, references and rename, finding its positions by searching the text rather than by number.

```voltaic
data Square
  side f64

  pub perimeter : f64
  perimeter = 4.0 * side

  Shape
    area : f64
    area = side * side

class Shape
  area : &Self -> f64

  describe : &Self -> &'static str
  describe it = "a shape"

total : Square -> f64
total sq =
  doubled = sq.side * 2.0
  doubled + sq.area ()

scaled : Square -> f64
scaled sq = total sq * 2.0

counted : Vec u64 -> usize
counted xs = xs.len ()

main : ()
main =
  area = total (Square { side = 2.0 })
  println! \-> "{area} {(scaled (Square { side = 1.0 }))} {(counted (vec! \-> 1))}"
  ()

paired : u64 -> Vec u64
paired n = vec![n, n]
```
