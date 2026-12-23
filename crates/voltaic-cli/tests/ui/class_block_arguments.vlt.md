# A class block with the wrong number of arguments

A class block names its class with as many type arguments as the class declares: `Scale`
takes one, so a bare `Scale` and a `Tally f64` are both refused.

```voltaic
class Scale t
  scale : &Self -> t -> t

class Tally
  total : &Self -> i32

data Meters
  value f64

  Scale
    scale : f64 -> f64
    scale by = value * by

  Tally f64
    total : i32
    total = 1

main : ()
main = ()
```
