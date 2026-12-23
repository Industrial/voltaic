# Prose above a receiver equation

The prose above a receiver equation that implements a class is the method's doc comment and
is written once, not again inside its body.

```voltaic
data Square
  side f64

class Shape
  area : &Self -> f64
```

The area of a square is the square of its side.

```voltaic
area (s Square) = s.side * s.side

main : ()
main =
  s = Square {
    side = 3.0,
  }
  println! \-> "{(.area s)}"
  ()
```
