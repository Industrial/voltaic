# checked_own

`after` requires `i + 1 < xs.len` and is marked `@checked`, so its own obligation is not assumed: `from_outside` calls it with nothing proved and is refused.

```voltaic
get : &[u8] -> usize -> u8
get (xs where i < len) i = xs[i]

@checked
after : &[u8] -> usize -> u8
after xs (i where i + 1 < xs.len) = get xs i

from_outside : &[u8] -> usize -> u8
from_outside xs i = after xs i
```
