# Do nested

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: do nested. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
paired : Result u8 String -> Result u8 String -> Result (u8, u8) String
paired ma mb = do
  a <- ma
  b <- do
    c <- mb
    Ok c
  Ok (a, b)
```
