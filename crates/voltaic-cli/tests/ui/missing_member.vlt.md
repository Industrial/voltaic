# A missing class member

A receiver equation attaches `area` to `Shape`, and `Shape` also requires `scaled`, which
has no default: the diagnostic names what is missing rather than leaving it to rustc's
E0046 (doc 96 §5.5). `describe` has a default, so it is not missing.

```voltaic
data Square
  side f64


class Shape
  area : &Self -> f64
  scaled : &Self -> f64 -> f64
  describe : &Self -> &'static str
  describe it = "a shape"

area (s Square) = s.side * s.side
```
