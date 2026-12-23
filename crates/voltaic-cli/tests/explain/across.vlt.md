# across

`across` reads the `x` field of a `Point`. `voltaic explain` prints the mode inferred for `p`: a shared borrow.

```voltaic
data Point
  x f64
  y f64

across : &Point -> f64
across p = p.x
```
