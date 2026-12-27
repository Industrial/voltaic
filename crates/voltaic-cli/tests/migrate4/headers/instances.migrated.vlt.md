# The instance headers the `headers` rewrite moves under their types

Each instance below is a 3.x header for a type this file declares: a foreign class, a
multi-parameter class this file declares, a constrained instance written with `given`,
and an inherent block that carries an attribute. The rewrite moves each under its type as
the block of [doc 141 §4](<../../../../../docs/141 - Names, Records and Declarations.md#45-the-migrator-rewrite>),
and the Rust is byte for byte what it was: each instance already follows its type, so the
move keeps the impls in their order (#698).

```voltaic
import std::fmt::Display

class Scale t
  times : &Self -> t -> f64

data Square
  side f64

  std::fmt::Display
    fmt : &Self -> &mut std::fmt::Formatter '_ -> std::fmt::Result
    fmt it f = write! \-> f \-> "square of {it.side}"

data Meters f64

  Scale f64
    times : &Self -> f64 -> f64
    times k = it.0 * k

data Shouted a

  Display a => Display
    fmt : &Self -> &mut std::fmt::Formatter '_ -> std::fmt::Result
    fmt it f = write! \-> f \-> "{it.0}!"

data Server = Server

  @allow dead_code
  Self
    fresh : Self
    fresh = Server

main : ()
main =
  square = Square {
    side = 2.0,
  }
  println! \-> "{square} {((Meters 2.0).times 3.0)} {(Shouted 1)}"
  ()
```
