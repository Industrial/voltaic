# A missing name

A declaration must begin with a name, and a string literal is not one: `VLT0103`.

```voltaic
main : ()
main =
  println! \-> "{1}"
  ()

"x" : ()
"x" =
  println! \-> "{2}"
```
