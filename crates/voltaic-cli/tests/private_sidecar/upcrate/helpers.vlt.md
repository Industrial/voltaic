# The upstream crate's private helper

`built` is private and returns an `Option`, so its row in this file's sidecar is a fallible
one. `thing` is the name the dependant imports (#685).

```voltaic
built : u32 -> Option u32
built n = n.checked_add 1

pub thing : u32 -> u32
thing n = (built n).unwrap_or 0
```
