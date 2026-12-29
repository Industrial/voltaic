# main

The `down` crate uses each feature of `up` across the crate boundary: an instance of
`up`'s class under its own type, its own class instanced for `up`'s type at top level, a
template at `Result` through an instance published away from its class, a state-indexed
literal and a derive through `up`'s wrapper. Then it prints what `up` did with them in its
own files.

```voltaic
import up::door::{Closed, Door}
import up::monad::both
import up::result_monad::Monad
import up::shape::Shape
import up::square::Square
import up::wrap::Shouted

class Label
  label : &Self -> String

data Circle
  r f64

  Shape
    area = 3.0 * r * r

    describe = "a circle"

Label Square
  label it = format! \-> "square of side {it.side}"

@derive Display via Shouted
data Name String

checked : Result u8 String -> Result u8 String -> Result (u8, u8) String
checked x y = both x y

main : ()
main =
  s = Square {
    side = 2.0,
  }
  c = Circle {
    r = 1.0,
  }
  println! \-> "{(s.describe ())} {(s.area ())}"
  println! \-> "{(c.describe ())} {(c.area ())}"
  println! \-> "{(s.label ())}"
  println! \-> "{(both (Some 1) (Some 2)) | ?}"
  println! \-> "{(checked (Ok 1) (Ok 2)) | ?}"
  refused : Result u8 String = Err $ String::from "no"
  println! \-> "{(up::result_monad::checked (Ok 1) refused) | ?}"
  door : Door Closed = Door {
    name = String::from "back",
    opened = 2,
  }
  opened = door.open ()
  println! \-> "{opened.name} {opened.opened}"
  near = up::uses::shut $ String::from "front"
  ajar = near.open ()
  println! \-> "{ajar.name} {ajar.opened}"
  named = Name $ String::from "down"
  println! \-> "{named}"
  hello = up::uses::greeting ()
  println! \-> "{hello}"
  println! \-> "{(up::uses::described 7)}"
  ()
```
