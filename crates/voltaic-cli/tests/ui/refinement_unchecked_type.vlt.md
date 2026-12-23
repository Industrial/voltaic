# A refined type with no runtime check

VLT0804: a refined type names the function that checks it at run time. Without one,
nothing at the boundary would establish the predicate.

```voltaic
data Port u16 where it.0 >= 1

main : ()
main =
  one = Port 1
  println! \-> "{one.0}"
  ()
```
