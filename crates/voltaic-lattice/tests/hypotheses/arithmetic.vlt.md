# Arithmetic

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: arithmetic. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
step : &[u8] -> usize -> i32 -> u8
step xs i n =
  mut k = n
  k += 1
  | i + 1 < xs.len () && k + 1 < 9 = probe xs i k
  | _                              = 0
```
