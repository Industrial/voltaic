# An unterminated interpolation

An interpolation whose `{` is never closed before the string ends: `VLT0005`.

```voltaic
main : ()
main =
  print "a {1 + 2"
```
