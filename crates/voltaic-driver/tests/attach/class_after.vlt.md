# A class declared after the receiver equation

`area (s Square)` is written above the `Shape` class it implements. `attach.rs` checks that `attach` still finds the class and builds the instance head, whatever the order of declarations.

```voltaic
data Square
  side f64

area (s Square) = s.side * s.side

class Shape
  area : &Self -> f64
```
