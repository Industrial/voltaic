# A class declared after an inline class block

`Square` carries an indented `Shape` block with its `area`, and the class itself comes later in the file. `attach.rs` checks the block is read as an instance of that class.

```voltaic
data Square
  side f64

  Shape
    area : f64
    area = side * side

class Shape
  area : &Self -> f64
```
