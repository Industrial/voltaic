# An unterminated attribute

An attribute whose `[` is never closed: `VLT0007`.

```voltaic
#[derive(Debug)
main : ()
main =
  println! \-> "{1}"
```
