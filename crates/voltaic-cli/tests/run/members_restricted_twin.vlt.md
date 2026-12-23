# members_restricted_twin

The receiver-equation twin of members_restricted.vlt: the same program, written the long way.

```voltaic
data Shape
  w f64
  h f64

pub(crate) area : &Self -> f64
area (it Shape) = it.w * it.h

pub(in crate) grow : &Self -> f64 -> f64
grow (it Shape) k = it.w + k

main : ()
main =
  s = Shape {
    w = 2.0,
    h = 1.75,
  }
  println! \-> "{s.grow 0.0} {s.area ()}"
  ()
```
