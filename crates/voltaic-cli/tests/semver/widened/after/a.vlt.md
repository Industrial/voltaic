# widened

`peek` takes `&Counter` where an earlier version took `&mut Counter`, which widens what callers may pass: a compatible change.

```voltaic
data Counter
  n u64

pub peek : &Counter -> u64
peek c = c.n
```
