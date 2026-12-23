# Unrelated statement

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: unrelated statement. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
grow : Vec i64 -> usize -> i64 -> i64
grow xs i k =
  | i < xs.len =
    m = k + 1
    probe xs i m
  | _          = 0
```
