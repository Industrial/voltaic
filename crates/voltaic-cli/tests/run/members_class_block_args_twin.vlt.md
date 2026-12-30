# members_class_block_args_twin

The `instance` twin of members_class_block_args.vlt: the same program, with each impl written under its header.

```voltaic
class Scale t
  scale : &Self -> t -> t

data Meters
  value f64

  Scale f64
    scale : &Self -> f64 -> f64
    scale by = value * by

  Scale i32
    scale : &Self -> i32 -> i32
    scale by = by * 2

main =
  m      = Meters value: 1.5
  wide   = 2.0 : f64
  narrow = 3 : i32
  print "{(.scale wide m)} {(.scale narrow m)}"
```
