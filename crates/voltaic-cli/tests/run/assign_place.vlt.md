# assign_place

#511, run (doc 140 §5.1). A target that is a place and not a bare name, a field, an index
or a dereference, is always an assignment, at any depth.

```voltaic
data Point
  x i64
  y i64

main =
  p = Point {
    x = 1,
    y = 2,
  }
  p.x = 10
  xs = vec! [1, 2, 3]
  xs[1] = 20
  n = 5
  r = &mut n
  *r = 50
  print "{p.x} {p.y} {xs:?} {n}"
```
