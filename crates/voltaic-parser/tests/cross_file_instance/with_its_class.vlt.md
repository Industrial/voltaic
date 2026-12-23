# An instance beside its class

The same `Square` instance as in [`instance_only`](instance_only.vlt.md), now with the `Shape` class declared above it in the same file. `cross_file_instance.rs` parses both and checks the members come out the same; lending the class's signatures to an unsigned member is the driver's job, not the parser's.

```voltaic
data Square
  side f64

class Shape
  const SIDES : u32

  area : &Self -> f64
  describe : &Self -> &'static str

instance Shape Square
  const SIDES : u32 = 4

  area it = it.side * it.side

  describe it = "a square"
```
