# An effect handler

A user-declared effect `Scale` and a handler `Double`. `scaled` calls the operation by its
bare name, Lattice infers that it needs `Scale`, and the driver threads the capability to
it as `&impl Scale`. The `.rs` half is the same program with the capability passed by
hand.

```voltaic
class Scale
  factor : &Self -> u32

data Double = Double

factor (d Double) = 2

scaled : u32 -> u32
scaled n = n * factor ()

pub doubled : u32 -> u32
doubled n =
  with Double
    scaled n
```
