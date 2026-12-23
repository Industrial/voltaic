# narrowed

`bump` now takes `&mut Counter` where an earlier version took a shared borrow, which narrows what callers may pass: a breaking change.

```voltaic
data Counter
  n u64

pub bump : &mut Counter -> ()
bump c =
  c.n += 1
  ()
```
