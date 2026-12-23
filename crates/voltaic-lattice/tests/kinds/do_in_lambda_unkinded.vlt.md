# Do in lambda unkinded

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: do in lambda unkinded. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
summed : Option u8 -> Vec (Option u8) -> Vec (Option u8)
summed y xs =
  add = \x -> do
    a <- x
    b <- y
    Some $ a + b
  (xs.into_iter ().map add).collect ()
```
