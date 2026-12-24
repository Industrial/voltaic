# top

#514 across files (doc 141 §6.6): `head` and `grow` are `shapes.vlt.md`'s, and their
parameter types reach this file only through its sidecar. The bare `xs` is borrowed as
it is for a callee of this file, `grow(&mut xs)` and `head(&xs)`, and `xs` is inferred
`mut` from the `&mut` it is lent (#518).

```voltaic
import crate::shapes::{grow, head}

pub first : i64
first =
  xs = vec![3, 4]
  grow xs
  head xs
```
