# mut_inferred_place

#518, run (doc 141 §4.2 source 3). An assignment through a field of a binding that holds
its value makes the binding `let mut`; one through a `&mut` reference does not, because the
reference is not what changes.

```voltaic
data Point
  x i64
  y i64

main =
  p = Point {
    x = 1,
    y = 2,
  }
  p.x := 10
  p.y += 5
  q = &mut p
  q.x += 1
  print "{p.x} {p.y}"
```
