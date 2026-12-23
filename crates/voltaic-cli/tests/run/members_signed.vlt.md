# members_signed

Signed and pub members under their data block (#320): each lowers to the receiver equation of members_signed_twin.vlt, and both emit the same Rust.

```voltaic
data Shape
  w f64
  h f64

  area : f64
  area = w * h

  pub grow : f64 -> f64
  grow k = w + k

  pub tag : i32
  tag = 1

main : ()
main =
  s = Shape {
    w = 2.0,
    h = 1.75,
  }
  println! \-> "{s.grow 0.0} {s.area ()} {s.tag ()}"
  ()
```
