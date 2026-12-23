# Passed shared

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: passed shared. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
scan : &[i64] -> usize -> usize
scan xs i =
  | i < xs.len () && f xs && g i = probe i
  | _                            = 0
```
