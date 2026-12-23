# For range rebound

A program for `hypotheses.rs`, which solves it with Lattice and checks the case its name gives: for range rebound. The test concerns what a branch tells the solver about a program point ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
walk : &[i64] -> i64
walk xs =
  mut it = (0..xs.len ()).into_iter ()
  loop
    Some i = it.next () else break
    f xs i
    probe i
    i = g ()
  0
```
