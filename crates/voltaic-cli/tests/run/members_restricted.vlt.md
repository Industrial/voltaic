# members_restricted

Members with a restricted visibility under their data block (#320): pub(crate) and pub(in crate) lower to the receiver equation of members_restricted_twin.vlt.

```voltaic
data Shape
  w f64
  h f64

  pub(crate) area : f64
  area = w * h

  pub(in crate) grow : f64 -> f64
  grow k = w + k

main : ()
main =
  s = Shape {
    w = 2.0,
    h = 1.75,
  }
  println! \-> "{s.grow 0.0} {s.area ()}"
  ()
```
