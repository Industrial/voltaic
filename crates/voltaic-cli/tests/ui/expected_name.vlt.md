# A missing name

A declaration must begin with a name, and a string literal is not one: `VLT0103`.

```voltaic
main : ()
main =
  print "{1}"
  ()

"x" : ()
"x" =
  print "{2}"
```
