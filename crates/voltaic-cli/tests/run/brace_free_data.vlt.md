# brace_free_data

#319, run. A record written as a header and indented `name Type` lines,
a record variant whose fields follow on deeper lines, and `@derive` for the
derives.

```voltaic
@derive Debug Clone PartialEq
data Point
  x f64
  y f64

data Shape
  = Circle
    radius f64
  | Square f64

area : Shape -> f64
area (Circle { radius }) = radius * radius * 3.0
area (Square side)       = side * side

main : ()
main =
  p = Point {
    x = 1.5,
    y = 2.5,
  }
  q = p.clone ()
  println! \-> "{p == q} {p.x + q.y}"
  println! \-> "{area (Circle { radius = 2.0 })} {area (Square 3.0)}"
  ()
```
