# measure

Units of measure, declared here and used from another file of this crate and from the
`down` crate. A unit's type and its arithmetic are declared once, in the file that
declares the unit: `mps` makes this file declare the type for metres per second, so every
file that imports `m` and `s` can divide one by the other.

```voltaic
pub unit m
pub unit s
pub unit mps = m/s

pub speed : f64 m -> f64 s -> f64 m/s
speed d t = d / t
```
