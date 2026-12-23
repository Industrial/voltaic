# A lazy binding with parameters

A module-scope `@lazy` binding becomes one `static`, so it cannot take a parameter: there
would be one value per argument, not one value.

```voltaic
@lazy
square : u64 -> u64
square n = n * n

main : ()
main =
  println! "{(square 4)}"
  ()
```
