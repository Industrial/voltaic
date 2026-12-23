# An instance beside its class

`Shape` and the `Square` instance in one file. `settle_members.rs` checks each unsigned member takes the class's signature, and that settling twice changes nothing.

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
