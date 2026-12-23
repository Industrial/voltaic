# Sites

A program for `locals.rs`, which solves it with Lattice and checks the case its name gives: sites. The test concerns how the plain walk binds a local to its value's type.

```voltaic
keep : &str -> usize
keep name = name.len ()

pair : u32 -> (u32, bool)
pair n = (n, n > 2)

whered name = held
  where
    held = keep name

whered_chain name = second
  where
    first  = name
    second = keep first

whered_tuple n = flag
  where
    (a, flag) = pair n

tested name =
  | keep name is held = held
  | _                 = 0

tested_literal n =
  | pair n is (m, true) = m
  | _                   = 0

tested_tuple n =
  | pair n is (a, flag) = flag
  | _                   = false

lambda_shared name =
  check = \s -> s == name && keep s > 2
  name

lambda_bound name =
  check = \u ->
    held = name
    keep held
  name
```
