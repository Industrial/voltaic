# Alias

A program for `tuples.rs`, which solves it with Lattice and checks the case its name gives: alias. The test concerns how a tuple expression and a written tuple type meet.

```voltaic
import voltaic_diag::Span

widen : usize -> usize -> Span
widen start end = (start, end + 1)
```
