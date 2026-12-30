# Case guards

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: case guards. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
pick : i64 -> i64 -> i64
pick n k =
  | k is _ and n > 10 = 0
  | k is _ and n > 0  = probe n
  | _                 = other n
```
