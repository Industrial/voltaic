# Written `?` the default supplies

A file written for 4.0, with no attribute, that still writes three `?`. On `h` the call is
kept with `~` and then propagated by hand, which is the call with nothing written; on `q`
the `?` is one the compiler supplies. Both go, and the Rust is the same. The third is a
statement, whose value 4.0 does not propagate, so deleting it would change the Rust, and it
stays.

```voltaic
halved : i32 -> Option i32
halved n =
  | n % 2 == 0 = Some $ n / 2
  | _          = None

quartered : i32 -> Option i32
quartered n =
  h = (~halved n)?
  q = (halved h)?
  (halved q)?
  Some q

main : ()
main =
  | quartered 8 is Some q = println "{q}"
  | _                     = ()
  ()
```
