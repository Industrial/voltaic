# Case literal guarded

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: case literal guarded. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
pick : i64 -> i64 -> i64
pick n k =
  | n is 0 and k > 1 = 0
  | _                = probe n
```
