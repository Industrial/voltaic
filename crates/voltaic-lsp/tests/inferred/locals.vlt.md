# Inferred types of locals

Locals of several kinds in `total` and `width`: arithmetic results, an annotated binding, a field read, and a comparison. `session.rs` checks the type hint the server shows after each unannotated local, and none after the annotated one.

```voltaic
data Point
  x    f64
  name String

total : u64 -> u64 -> u64
total a b =
  sum        = a + b
  doubled    = sum * 2
  kept : u64 = doubled
  kept

width : &Point -> f64
width p =
  across = p.x
  ready  = across > 0.0
  | ready = across
  | _     = 0.0
```
