# members_owned

Inference never picks an owned receiver for a receiver-less member that moves a field out (it picks &self, #320), so an owned-self member is written as a receiver equation with a by-value signature, take_name : Shape -> String, which gives an owned self. The twin, members_owned_twin.vlt, spells the receiver self -> and prints the same.

```voltaic
data Shape
  w    f64
  name String

take_name : Shape -> String
take_name (it Shape) = it.name

take_pair : Shape -> (f64, String)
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
