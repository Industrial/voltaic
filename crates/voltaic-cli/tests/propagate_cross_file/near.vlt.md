# near

The same-crate case: `double` and `initial` call `parse_num` and `first_char` from `crate::lib` and propagate, and `kept` marks its call with `~` to keep the `Result`.

```voltaic
@!voltaic::propagate

import crate::lib::{first_char, parse_num}

double : &str -> Result i32 String
double a =
  n = parse_num a
  Ok $ n * 2

initial : &str -> Option char
initial a =
  c = first_char a
  Some c

kept : &str -> Result i32 String
kept a =
  r = ~parse_num a
  r
```
