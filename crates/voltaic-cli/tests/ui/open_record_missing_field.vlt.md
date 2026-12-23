# A record missing an open record's field

A record reaches a function over an open record only with every field the record type
names. The diagnostic names the field and the record, not the generated trait rustc would
otherwise report as unimplemented.

```voltaic
data Point
  x f64
  y f64

label : &{ name String .. } -> String
label r = r.name.clone ()

main : ()
main =
  p = Point {
    x = 1.0,
    y = 2.0,
  }
  println! \-> "{(label (&p))}"
  ()
```
