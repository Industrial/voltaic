# Ladder

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: ladder. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
tier : i64 -> i64
tier spend
  | spend > 100 = 3
  | spend > 10  = probe spend
  | _           = other spend
```
