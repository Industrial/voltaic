# holes

`across` is `pub` and has no signature, which `require_signatures` refuses and for which it suggests one.

```voltaic
data Point
  x f64

pub across p = p.x
```
