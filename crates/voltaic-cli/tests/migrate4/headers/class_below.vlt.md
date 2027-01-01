# A class declared below its type

A block under `data Square` reads only the classes declared above it, so `area` moved
there would read as a method of `Square` rather than `Shape`'s member, and the rewrite
refused the file as manual. Since the owner's ruling of 2027-01-01 on #523 a top-level
class block may stand anywhere in the file that declares its type, so the word goes where
the header stands, below the class, and the Rust is byte for byte what it was.

```voltaic
data Square
  side f64

class Shape
  area : &Self -> f64

instance Shape Square
  area it = it.side * it.side
```
