# Units of measure in ASCII

The program of `units.vlt.md`, with `^` for a power and `*` for a product: `9.81 m/s^2`.
The two files emit the same Rust.
[Doc 104](<../docs/104 - 106 - Units of Measure.md>) is the design.

```voltaic
unit m
unit s
unit kg
unit N = kg*m/s^2

speed : f64 m -> f64 s -> f64 m/s
speed d t = d / t

fall : f64 s -> f64 m
fall t = 9.81 m/s^2 * t * t / 2.0

force : f64 kg -> f64 m/s^2 -> f64 N
force mass a = mass * a

main : ()
main =
  v = speed (100.0 m) (9.58 s)
  println! \-> "{v.0}"
  d = fall (2.0 s)
  println! \-> "{d.0}"
  f = force (70.0 kg) (9.81 m/s^2)
  println! \-> "{f.0}"
  ()
```
