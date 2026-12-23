# The retired `self`

The `self` keyword is deleted: the receiver is `it` in a body and an equation, and its
type is written `Self`.

```voltaic
import std::fmt::{self, Write}

data Counter
  value u32

bump : &mut self -> ()
bump (self Counter) =
  self.value += 1
  ()

label (it Counter) = "value {self.value}"
```
