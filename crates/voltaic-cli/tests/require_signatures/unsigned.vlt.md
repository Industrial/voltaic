# unsigned

`depth` is public and has no signature, while `across` has one. Only `depth` is reported.

```voltaic
data Point
  x f64
  y f64

  pub depth = y

  pub across : f64
  across = x
```
