# An instance with no class in the file

The `Shape` class is in another file, so the members stay unsigned. `settle_members.rs` checks that nothing is lent and nothing breaks.

```voltaic
data Square
  side f64

instance Shape Square
  const SIDES : u32 = 4

  area it = it.side * it.side

  describe it = "a square"
```
