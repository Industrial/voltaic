# Defaults

A program for `declarations.rs`, which solves it with Lattice and checks the case its name gives: defaults. The test concerns how Lattice reads a program's declarations.

```voltaic
data Square
  side f64

data Blob
  size f64

class Shape
  const SIDES : u32
  const CORNERS : u32 = 0

  area : &Self -> f64

  describe : &Self -> &'static str
  describe it = "a shape"

instance Shape Square
  const SIDES : u32 = 4

  area : &Self -> f64
  area it = it.side * it.side
```
