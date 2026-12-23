# Do declared return

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: do declared return. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
first : Vec u8 -> Option u8
first xs = do
  a <- xs.first ()
  Some a
```
