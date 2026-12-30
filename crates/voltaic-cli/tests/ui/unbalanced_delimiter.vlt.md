# An unbalanced delimiter

A `(` inside an interpolation that is never closed: `VLT0012`.

```voltaic
main : ()
main =
  print "{(1 + 2}"
```
