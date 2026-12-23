# circle

`Circle` is a `data` type that supplies the two members of `geo::shape::Shape` as equations in its body, with the class imported from another crate.

```voltaic
import geo::shape::Shape

data Circle
  radius f64

  area = 3.0 * radius * radius

  describe = "a circle"
```
