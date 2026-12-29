# A class declared below its type

A block under `data Square` reads only the classes declared above it, so `area` moved
there would read as a method of `Square` rather than `Shape`'s member. The rewrite refuses
the file as manual; moving the class above the type is the hand edit, and it moves the trait
ahead of the struct in the Rust.

```voltaic
data Square
  side f64

class Shape
  area : &Self -> f64

instance Shape Square
  area it = it.side * it.side
```
