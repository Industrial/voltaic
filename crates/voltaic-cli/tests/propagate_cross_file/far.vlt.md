# far

Under `@!voltaic::propagate`, `double` calls `geo::lib::parse_num`, a function in another crate, and propagates its error as if the function were in the same file.

```voltaic
@!voltaic::propagate

import geo::lib::parse_num

double : &str -> Result i32 String
double a =
  n = parse_num a
  Ok $ n * 2
```
