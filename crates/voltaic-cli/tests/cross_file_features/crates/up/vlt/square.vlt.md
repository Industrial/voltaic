# square

An instance of `Shape`, a class of another file, written as a class block under the type.
Its members write no signature: they take the ones `shape.vlt.md` publishes.

```voltaic
import crate::shape::Shape

pub data Square
  pub side f64

  Shape
    area = side * side

    describe = "a square"
```
