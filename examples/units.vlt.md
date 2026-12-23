# Units of measure

A quantity is written as physics writes it, `9.81 m/s²`, and a type puts the unit after
its number type, `f64 m`. `unit` declares a base unit, or a derived one equal to an
expression of others. Each unit lowers to a `#[repr(transparent)]` newtype, so adding
metres to seconds is a rustc error against this file, and the machine code is plain `f64`
arithmetic. This file and `units_ascii.vlt.md` are one program in two spellings,
superscripts and the middle dot here and `^` and `*` there, with the same Rust.
[Doc 104](<../docs/104 - 106 - Units of Measure.md>) is the design.

```voltaic
unit m
unit s
unit kg
unit N = kg·m/s²

speed : f64 m -> f64 s -> f64 m/s
speed d t = d / t

fall : f64 s -> f64 m
fall t = 9.81 m/s² * t * t / 2.0

force : f64 kg -> f64 m/s² -> f64 N
force mass a = mass * a

main : ()
main =
  v = speed (100.0 m) (9.58 s)
  println! \-> "{v.0}"
  d = fall (2.0 s)
  println! \-> "{d.0}"
  f = force (70.0 kg) (9.81 m/s²)
  println! \-> "{f.0}"
  ()
```
