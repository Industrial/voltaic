# Do from rows

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: do from rows. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
present : Option u8 -> Option u8 -> bool
present ma mb =
  found = do
    a <- ma
    b <- mb
    Some (a, b)
  found.is_some ()
```
