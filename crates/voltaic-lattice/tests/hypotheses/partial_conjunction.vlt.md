# Partial conjunction

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: partial conjunction. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
scan : i64 -> i64 -> i64 -> i64
scan i n k =
  | i < n && k.is_odd () = probe i
  | _                    = other i
```
