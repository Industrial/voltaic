# `else` on a method of unknown type

VLT0704: the method has no type Lattice knows, so `else` has no row to read.

```voltaic
main : ()
main =
  items = vec! \-> 1
  println! \-> "{(items.frobnicate () else 0)}"
  ()
```
