# Receiver

A program for `query.rs`, which solves it with Lattice and checks the case its name gives:
a borrowed receiver. A member whose signature writes `&Self` or `&mut Self` takes its
receiver as `&self` or `&mut self`, and its body names that receiver `self`, so Lattice
binds `self` to a reference to the owner rather than binding the spelling `&self`
([#743](https://github.com/Industrial/voltaic/issues/743)). The members are in a class
block, `Walk Cursor`, with their signatures restated, which is how Lattice sees them
without the driver; the receiver equations the compiler's own crates write become the
same members when the driver's `attach` places them.

```voltaic
data Cursor
  src String
  pos usize

class Walk
  rest : &Self -> usize
  bump : &mut Self -> usize

Walk Cursor
  rest : &Self -> usize
  rest it = 1

  bump : &mut Self -> usize
  bump it = 2
```
