# Early exit

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: early exit. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
first : i64 -> i64 -> i64
first i n =
  | i >= n =
    return 0
  probe i
```
