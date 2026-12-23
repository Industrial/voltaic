# Mutation

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: mutation. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
grow : Vec i64 -> usize -> i64
grow xs i =
  mut ys = xs
  | i < ys.len =
    ys.clear ()
    probe ys i
  | _          = 0
```
