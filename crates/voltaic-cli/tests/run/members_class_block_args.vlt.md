# members_class_block_args

A class block whose header names the class with its type arguments (#418): `Scale f64` under `Meters` is `impl Scale<f64> for Meters`, and a second block with other arguments is a second impl. The `instance` twin is members_class_block_args_twin.vlt; both emit the same Rust.

```voltaic
class Scale t
  scale : &Self -> t -> t

data Meters
  value f64

  Scale f64
    scale : f64 -> f64
    scale by = value * by

  Scale i32
    scale : i32 -> i32
    scale by = by * 2

main : ()
main =
  m = Meters {
    value = 1.5,
  }
  wide   = 2.0 : f64
  narrow = 3 : i32
  println! \-> "{(.scale wide m)} {(.scale narrow m)}"
  ()
```
