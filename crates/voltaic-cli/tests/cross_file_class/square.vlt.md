# square

`Square` supplies `area` and `describe` for the `Shape` class imported from `shape.vlt.md`, writing no signatures: they come from the class's published requirements.

```voltaic
import crate::shape::Shape

data Square
  side f64

  area = side * side

  describe = "a square"
```
