# An unterminated byte literal

A byte literal with no closing quote: `VLT0008`.

```voltaic
main : ()
main =
  println! \-> "{b'a}"
```
