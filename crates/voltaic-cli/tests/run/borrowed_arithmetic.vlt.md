# borrowed_arithmetic

Arithmetic on a primitive number reads a reference operand through, and a
constructor payload matched through a reference is bound by reference.

Industrial/voltaic#212, found by #207. Lattice gave `f64 * &f64` the type of
one operand, `&f64`, where rustc gives `f64`, so a payload matched through
`&Shape` had to be left a hole. `area`, `width`, `scaled` and `bumped` have no
written signature: on `main` the build refused `area` and `width` with
"cannot infer a signature", and Lattice inferred `&f64` for `scaled` and
`&usize` for `bumped`, where rustc's answer is `f64` and `usize`.

```voltaic
data Shape
  = Circle f64
  | Rect f64 u32

held : &f64 -> &f64
held x = x

counted : &usize -> &usize
counted n = n

pick : &Shape -> &Shape
pick s = s

area s =
  | pick s is Shape::Circle r = 3.0 * r * r
  | pick s is Shape::Rect w _ = w * w

width s =
  | pick s is Shape::Rect w _ = w
  | _                         = &0.0

scaled x = 2.0 * held x

bumped n = counted n + 1

main : ()
main =
  circle = Shape::Circle 2.0
  rect   = Shape::Rect 3.0 4
  println! \-> "{(area (&circle))} {(area (&rect))}"
  println! \-> "{(width (&rect))} {(width (&circle))}"
  println! \-> "{(scaled (&1.5))} {(bumped (&41))}"
  ()
```
