# Two classes with one member name

`Measured` and `Sized` both declare `size`. `attach.rs` checks that a receiver equation named `size` is attached to neither by guesswork: the heads `attach` builds are those the file spells.

```voltaic
data Square
  side f64

class Measured
  size : &Self -> f64

class Sized
  size : &Self -> f64

size (s Square) = s.side
```
