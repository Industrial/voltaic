# Loop mutation

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: loop mutation. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
count : usize -> usize -> usize
count i n =
  mut j = i
  | j < n =
    loop
      probe j
      j += 1
  j
```
