# use_shape

`area` reads `Shape.side` where `Shape` is in another file and is not imported, so resolution finds it by name among the siblings.

```voltaic
area : &Shape -> f64
area s = s.side
```
