# An inconsistent dedent

A dedent of two spaces matches no enclosing indentation level: `VLT0002`.

```voltaic
main : ()
main =
    println! \-> "{1}"
  println! \-> "{2}"
```
