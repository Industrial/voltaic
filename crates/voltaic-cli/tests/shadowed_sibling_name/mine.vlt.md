# mine

`mine` defines its own `argument`, a plain function, and `width` calls it under `@!voltaic::propagate`. A sibling file defines a fallible `argument` too; the local one shadows it, so `width` does not propagate.

```voltaic
@!voltaic::propagate

argument : &str -> usize
argument s = s.len ()

width : &str -> Result usize String
width s =
  n = argument s
  Ok n
```
