# Passed on

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: passed on. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
scan : &mut Vec i64 -> usize -> usize
scan xs i =
  | i < xs.len () && f xs = probe i
  | _                     = 0
```
