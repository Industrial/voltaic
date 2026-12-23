# An unknown escape

`\q` is not an escape sequence: `VLT0009`.

```voltaic
main : ()
main =
  println! \-> "a \q b"
```
