# Plain

A program for `locals.rs`, which solves it with Lattice and checks the case its name gives: plain. The test concerns how the plain walk binds a local to its value's type.

```voltaic
keep : &str -> usize
keep name = name.len ()

moved name =
  held = name
  keep held

chained name =
  first  = name
  second = first
  keep second

shadowed name =
  name = keep name
  name

ascribed name =
  held : &str = name
  held

shorter name =
  | keep name > 3 is true  = keep name
  | keep name > 3 is false = 0

bound name =
  held = name
  keep held

scoped name =
  | keep name > 3 =
    inner = name
    keep inner
  | _             = 0

pair : u32 -> (u32, bool)
pair n = (n, n > 2)

through n =
  p = pair n
  p.0

split n =
  (a, b) = pair n
  b

cased n =
  (a, flag) = pair n
  flag
```
