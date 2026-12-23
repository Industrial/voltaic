# point

The upstream crate: `Point` has two fields and a public member `depth`, which is its `y`.

```voltaic
data Point
  x f64
  y f64

  pub depth : f64
  depth = y
```
