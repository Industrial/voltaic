# Written

A program for `tuples.rs`, which solves it with Lattice and checks the case its name gives: written. The test concerns how a tuple expression and a written tuple type meet.

```voltaic
inc : u32 -> u32
inc n = n + 1

both : u32 -> (u32, u32)
both n = (inc n, inc n)

wrong : u32 -> (u32, bool)
wrong n = (inc n, inc n)
```
