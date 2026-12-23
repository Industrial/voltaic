# Fields

A program for `tuples.rs`, which solves it with Lattice and checks the case its name gives: fields. The test concerns how a tuple expression and a written tuple type meet.

```voltaic
inc : u32 -> u32
inc n = n + 1

pair : u32 -> (u32, bool)
pair n = (n, true)

first n = (pair n).0

second n = (pair n).1

inner n = (pair n, 'c').0.1

counted n = inc (pair n).0

beyond n = (pair n).2
```
