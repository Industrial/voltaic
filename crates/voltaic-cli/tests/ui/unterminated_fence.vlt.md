# An unterminated block comment

A `{-` block comment that is never closed: `VLT0006`.

```voltaic
main : ()
main =
  println! \-> "{1}"

{- never closed
```
