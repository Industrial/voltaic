# members_signed_twin

The receiver-equation twin of members_signed.vlt: the same program, written the long way.

```voltaic
data Shape
  w f64
  h f64

area : &Self -> f64
area (it Shape) = it.w * it.h

pub grow : &Self -> f64 -> f64
grow (it Shape) k = it.w + k

pub tag : &Self -> i32
tag (it Shape) = 1

main : ()
main =
  s = Shape {
    w = 2.0,
    h = 1.75,
  }
  println! \-> "{s.grow 0.0} {s.area ()} {s.tag ()}"
  ()
```
