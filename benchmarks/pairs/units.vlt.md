# Units of measure

Units of measure. Each unit is a `#[repr(transparent)]` newtype and its arithmetic is one
inlined operator impl, so dividing metres by seconds compiles to the same IR as dividing
two `f64`s.

```voltaic
unit m
unit s

speed : f64 m -> f64 s -> f64 m/s
speed d t = d / t * 2.0 - 1.0 m/s
```
