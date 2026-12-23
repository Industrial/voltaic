# hexagon

`Hexagon` supplies `area` and `describe` for the `Shape` class imported with a `crate::` path, one file over.

```voltaic
import crate::shape::Shape

data Hexagon
  side f64

  area = 2.6 * side * side

  describe = "a hexagon"
```
