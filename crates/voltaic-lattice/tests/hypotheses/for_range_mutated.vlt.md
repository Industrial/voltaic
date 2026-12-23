# For range mutated

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: for range mutated. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
walk : i64 -> i64
walk n =
  mut m = n
  mut it = (0..m).into_iter ()
  loop
    Some i = it.next () else break
    probe i
    m -= 1
  0
```
