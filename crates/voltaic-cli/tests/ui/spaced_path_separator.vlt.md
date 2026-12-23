# A spaced path separator

`::` joins a path and takes no space before it. `x :: u64` is refused with `VLT0110`,
which says to write `:` to annotate a type.

```voltaic
main : ()
main =
  x = 7
  y = x :: u64
  println! \-> "{y}"
```
