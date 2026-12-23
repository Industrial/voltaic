# units_mixed

#141: spellings may be mixed inside one unit, and equivalent spellings are
one type. `m·s⁻²` and `m/s^2` are both `MPerS2`, a ratio of one unit is a
plain number, and the compound assignments work on a quantity.

```voltaic
unit m
unit s
unit kg
unit N = kg·m/s^2

pull : f64 kg -> f64 m·s⁻² -> f64 N
pull mass a = mass * a

ratio : f64 m -> f64 m -> f64
ratio a b = a / b

main : ()
main =
  f = pull (2.0 kg) (9.5 m/s^2)
  println! \-> "{f.0}"
  mut d = 1.5 m
  d += 2.0 m
  d *= 2.0
  println! \-> "{d.0}"
  back = -d
  println! \-> "{back.0}"
  println! \-> "{(ratio d (0.5 m))}"
  ()
```
