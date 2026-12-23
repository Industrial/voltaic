# union_member

Three functions returning different error types, `ParseError`, `std::num::ParseIntError` and `RangeError`, so a union of the three is what a caller of all of them sees; the test adds and removes a member to classify the change.

```voltaic
data ParseError
  = Blank "the input is blank"

data RangeError
  = TooLarge u16 "{0} is out of range"

nonblank : &str -> Result String ParseError
nonblank text =
  | text.is_empty () = Err Blank
  | _                = Ok $ text.trim ().to_string ()

number : &str -> Result u16 std::num::ParseIntError
number text = text.parse ()

bounded : u16 -> Result u16 RangeError
bounded n =
  | n > 1000 = Err $ TooLarge n
  | _        = Ok n

pub load text =
  present = (nonblank text)?
  n       = (number $ &present)?
  m       = (bounded n)?
  Ok $ m * 2
```
