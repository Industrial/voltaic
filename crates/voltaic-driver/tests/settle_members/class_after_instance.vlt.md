# A class after its instance

The `Square` instance is written above the `Shape` class. `settle_members.rs` checks the class's signatures are still lent to the members.

```voltaic
data Square
  side f64

instance Shape Square
  area it = it.side * it.side

class Shape
  area : &Self -> f64
```
