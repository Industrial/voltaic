# mine

`mine` defines its own `argument`, a plain function, and `width` calls it. A sibling file defines a fallible `argument` too; the local one shadows it, so `width` does not propagate.

```voltaic
argument : &str -> usize
argument s = s.len ()

width : &str -> Result usize String
width s =
  n = argument s
  Ok n
```
