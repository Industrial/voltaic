# receiverless

Members of `Point` that are public and written without a receiver, `across` and `scaled`, each with its signature, so the requirement is met.

```voltaic
data Point
  x f64
  y f64

  pub across : f64
  across = x

  pub scaled : f64 -> f64
  scaled k = x * k
```
