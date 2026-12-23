# A chain continuing a closure argument

A method chain continuing a closure argument is refused, not miscompiled (a link with
arguments ends a chain; bracket the receiver instead).

```voltaic
-- leaf: v9
-- gap: G6
pub doubled : Vec u32 -> Vec u32
doubled xs = xs.into_iter ().map (\x -> x * 2).collect ()
```
