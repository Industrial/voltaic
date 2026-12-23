# written_receiver

`voltaic sig` prints a member's written receiver mode, which is a pin (#653): `bump` and `take` print `it unique` and `it owned` although nothing in either body demands more than a shared reference. `peek` and `size` do not write the receiver, and print what Lattice inferred.

```voltaic
data Cursor
  pos usize

  bump : &mut Self -> usize
  bump = pos

  take : Self -> usize
  take = pos

  read : &Self -> usize
  read = pos

  size : usize
  size = pos

  peek = pos

main : ()
main = ()
```
