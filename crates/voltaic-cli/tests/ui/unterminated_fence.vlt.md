# An unterminated block comment

A `{-` block comment that is never closed: `VLT0006`.

```voltaic
main : ()
main =
  print "{1}"

{- never closed
```
