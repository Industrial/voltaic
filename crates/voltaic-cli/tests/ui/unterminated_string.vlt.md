# An unterminated string

A string with no closing quote: `VLT0003`. The literal is bound rather than interpolated,
so the string scanner meets the missing quote before the interpolation scanner would.

```voltaic
main : ()
main =
  s = "hello
  ()
```
