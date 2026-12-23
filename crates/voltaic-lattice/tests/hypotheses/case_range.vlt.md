# Case range

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: case range. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
grade : i64 -> i64
grade n =
  | n is 1..=9 = probe n
  | _          = other n
```
