# An unbalanced delimiter

A `(` inside an interpolation that is never closed: `VLT0012`.

```voltaic
main : ()
main =
  println! \-> "{(1 + 2}"
```
