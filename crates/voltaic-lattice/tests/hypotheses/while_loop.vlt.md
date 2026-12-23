# While loop

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: while loop. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
count : usize -> usize -> usize
count i n =
  mut j = i
  loop
    | !(j < n) =
      break
    probe j
    j += 1
  j
```
