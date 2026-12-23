# Lambda

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: lambda. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
scale : Vec i64 -> i64 -> Vec i64
scale xs n =
  | n > 0 = (xs.iter ().map (\k -> probe k + n)).collect ()
  | _     = xs
```
