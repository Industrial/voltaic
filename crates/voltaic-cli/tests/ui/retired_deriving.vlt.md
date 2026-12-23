# The retired `deriving` clause

VLT0118: the `deriving` clause is refused; write `@derive` above the declaration.

```voltaic
data Point
  x f64
  y f64
deriving (Debug, Clone)
```
