# Outside fragment

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: outside fragment. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
scan : i64 -> i64 -> i64 -> i64
scan i j n =
  | i >= 0 =
    | i * j < n = probe i j
    | _         = other i j
  | _      = 0
```
