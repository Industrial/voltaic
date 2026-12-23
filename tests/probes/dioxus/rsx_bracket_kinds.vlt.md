# The bracket kinds of a macro body

The bracket kind of a verbatim body is preserved.

```voltaic
-- leaf: v2
items : Vec u32
items = vec! [1, 2, 3]

ready : bool
ready = matches! (Some(3), Some(n) if n > 2)
```
