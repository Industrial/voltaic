# uses

Every feature of this crate, used from a file other than the one that declares it: a
derive through a wrapper of `wrap.vlt.md`, a state-indexed literal of `door.vlt.md`, and an
instance for `u32`, a foreign type, of the class in `shape.vlt.md`.

```voltaic
import crate::door::{Closed, Door}
import crate::shape::Shape
import crate::wrap::Shouted

@derive Display via Shouted
pub data Greeting String

pub greeting : Greeting
greeting = Greeting $ String::from "hello"

pub shut : String -> Door Closed
shut name = Door {
  name,
  opened = 0,
}

Shape u32
  area it = 0.0

  describe it = "a number"

pub described : u32 -> String
described n = format! \-> "{(n.describe ())} {(n.area ())}"
```
