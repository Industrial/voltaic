# Do ascribed

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: do ascribed. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
has_first : Vec u8 -> bool
has_first xs =
  found : Option u8 = do
    a <- xs.first ()
    Some a
  found.is_some ()
```
