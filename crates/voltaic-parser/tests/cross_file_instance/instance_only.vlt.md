# An instance without its class

A `Shape` instance for `Square` whose class is declared in another file. Its members carry no signatures, so the parser has to accept them as unsigned equations. `cross_file_instance.rs` checks that they parse and what they parse to.

```voltaic
data Square
  side f64

instance Shape Square
  const SIDES : u32 = 4

  area it = it.side * it.side

  describe it = "a square"
```
