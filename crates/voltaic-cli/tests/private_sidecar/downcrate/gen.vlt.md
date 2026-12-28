# The caller

It imports `thing` from the upstream crate and `built` from its own crate, and propagates
`built`'s error, so the call must keep its question mark.

```voltaic
@!voltaic::propagate

import upcrate::helpers::thing

import crate::sig::built

pub run : &str -> Result String String
run s =
  out = built s
  Ok $ format "{out}{(thing 1)}"
```
