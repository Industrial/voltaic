# members_implicit_twin

The explicit-receiver twin of members_implicit.vlt: the same program with every receiver spelled in its signature.

```voltaic
data Shape
  w    f64
  h    f64
  name String

  area : f64
  area = w * h

  grow : f64 -> ()
  grow k =
    w += k
    ()

  scaled : f64 -> f64
  scaled k = w * k

  into_name : String
  into_name = name.clone ()

main : ()
main =
  mut s = Shape {
    w = 2.0,
    h = 1.5,
    name = "box".to_string (),
  }
  s.grow 1.0
  println! \-> "{s.area ()} {s.scaled 2.0} {s.into_name ()}"
  ()
```
