# The retired `instance` header

The `instance` header is deleted for a class declared in the program: each member names
its type itself. `VLT0118`, and `voltaic migrate --headers` removes it.

```voltaic
data Square
  side f64


class Shape
  area : &Self -> f64

instance Shape Square
  area it = it.side * it.side

main : ()
main =
  s = Square {
    side = 2.0,
  }
  println! \-> "{(.area s)}"
  ()
```
