# main

A program that compiles but warns: `n.unwrap ()` panics on `None`, and the warning is what the test looks for.

```voltaic
main : ()
main =
  n : Option u8 = Some 1
  x             = n.unwrap ()
  println! \-> "{x}"
  ()
```
