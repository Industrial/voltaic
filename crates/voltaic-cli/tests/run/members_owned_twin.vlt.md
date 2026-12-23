# members_owned_twin

The twin of members_owned.vlt with the receiver spelled self -> in the signature: same output.

```voltaic
data Shape
  w    f64
  name String

take_name : Self -> String
take_name (it Shape) = it.name

take_pair : Self -> (f64, String)
take_pair (it Shape) = (it.w, it.name)

main : ()
main =
  a = Shape {
    w = 2.0,
    name = "box".to_string (),
  }
  b = Shape {
    w = 3.0,
    name = "crate".to_string (),
  }
  println! \-> "{a.take_name ()} {b.take_pair ().1}"
  ()
```
