# Conjunction

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: conjunction. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
get : Vec i64 -> i64 -> i64
get xs i =
  | i >= 0 and i < xs.len = probe xs i
  | _                     = other xs i
```
