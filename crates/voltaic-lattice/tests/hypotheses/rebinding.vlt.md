# Rebinding

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: rebinding. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
grow : Vec i64 -> usize -> usize
grow xs i =
  | i < xs.len =
    i = 7
    probe xs i
  | _          = 0
```
