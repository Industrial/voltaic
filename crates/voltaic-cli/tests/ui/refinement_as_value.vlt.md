# A refined function passed as a value

VLT0803: a function that refines a parameter must be called directly, with every argument,
or its refinement could not be checked where it is used.

```voltaic
head : &[i64] -> i64
head (xs where xs.len > 0) = xs[0]

main : ()
main =
  pick = head
  ()
```
