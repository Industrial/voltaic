# Case binding

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: case binding. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
pick : i64 -> Option i64 -> i64
pick n m =
  | n > 0 =
    | m is Some n = probe n
    | m is None   = other n
  | _     = 0
```
