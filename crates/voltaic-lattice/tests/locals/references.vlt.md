# References

A program for `locals.rs`, which solves it with Lattice and checks the case its name gives: references. The test concerns how the plain walk binds a local to its value's type.

```voltaic
data Shape
  = Circle f64
  | Rect f64 u32

data Meters f64

held : u32 -> &f64
held n = &1.5

counted : u32 -> &usize
counted n = &3

measured : u32 -> &Meters
measured n = &Meters 1.0

pick : &Shape -> &Shape
pick s = s

scaled n = 2.0 * held n

squared n = held n * held n

shifted n = held n + 1.0

bumped n = counted n + 1

owned n = n * 2 + 1

combined n = measured n + measured n

area s =
  | pick s is Circle r = 3.0 * r * r
  | pick s is Rect w _ = w * w

width s =
  | pick s is Rect w _ = w
  | _                  = &0.0

sides s =
  | pick s is Rect _ count = count + 1
  | pick s is Circle _     = 0
```
