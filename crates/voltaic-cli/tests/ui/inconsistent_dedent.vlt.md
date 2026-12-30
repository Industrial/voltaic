# An inconsistent dedent

A dedent of two spaces matches no enclosing indentation level: `VLT0002`.

```voltaic
main : ()
main =
    print "{1}"
  print "{2}"
```
