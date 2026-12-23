# Given

A program for `locals.rs`, which solves it with Lattice and checks the case its name gives: given. The test concerns how the plain walk binds a local to its value's type.

```voltaic
widen : given <U: From<T>, T> T -> U
widen x = x.into ()

direct : u32 -> u64
direct n = widen n

held : u32 -> u64
held n =
  wide : u64 = widen n
  wide

measured : given <'a, F: Fn(&'a str) -> usize, const N: usize> F -> [u8; N] -> usize
measured f bytes = f "abc" + bytes.len ()
```
