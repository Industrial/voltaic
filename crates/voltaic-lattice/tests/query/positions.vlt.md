# Positions

A program for `query.rs`, which solves it with Lattice and checks the case its name gives: positions. The test concerns the query layer over Lattice's solved judgements ([doc 109](<../../../../docs/109 - 111 - The Query Layer.md>)).

```voltaic
keep : &str -> usize
keep name = name.len ()

measured name =
  held          = keep name
  total : usize = held + 1
  total

paired n =
  check = \m -> m > n
  check 3

later name =
  first  = keep name
  second = first
  second
```
