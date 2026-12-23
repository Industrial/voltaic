# unit_mismatch

#141: the arguments are the wrong way round, seconds where metres belong.
Each unit is its own newtype, so line 12 is rustc's `E0308`.

```voltaic
unit m
unit s

speed : f64 m -> f64 s -> f64 m/s
speed d t = d / t

main : ()
main =
  v = speed (9.58 s) (100.0 m)
  println! \-> "{v.0}"
  ()
```
