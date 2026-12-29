# aliased

`Depth` is an alias of `f64`, so the body and the written result unify, and the
definition's type is spelled the way the solver resolved it.

```voltaic
pub type Depth = f64

pub deepest : u32 -> Depth
deepest n = 1.5
```
