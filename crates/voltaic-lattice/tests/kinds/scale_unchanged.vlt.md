# Scale unchanged

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: scale unchanged. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
@repr transparent
data Meters f64

class Scale t
  times : &Self -> t -> f64

instance Scale f64 Meters
  times : &Self -> f64 -> f64
  times it k = it.0 * k

instance Scale u32 Meters
  times : &Self -> u32 -> f64
  times it k = it.0 * f64.from k
```
