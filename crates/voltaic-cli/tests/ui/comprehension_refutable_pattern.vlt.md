# A refutable generator pattern

A generator's pattern is a closure parameter, so it must match every element; one that can
fail is refused rather than dropped.

```voltaic
main : ()
main =
  pairs = [(1, 2), (3, 4)]
  ones = [b | (1, b) in pairs]
  print "{ones | ?}"
  ()
```
