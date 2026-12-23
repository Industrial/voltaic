# Generic signatures

A program for `query.rs`, which solves it with Lattice and checks the case its name gives: generic signatures. The test concerns the query layer over Lattice's solved judgements ([doc 109](<../../../../docs/109 - 111 - The Query Layer.md>)).

```voltaic
sum_of : Vec u64 -> usize
sum_of xs = xs.len ()

pub total xs = sum_of xs
```
