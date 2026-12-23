# A pattern in a const comprehension

A const comprehension lowers to an indexed loop, which binds one name per generator; a
generator that draws a pattern is refused there.

```voltaic
const FIRSTS : [u32; 2] = [a | (a, _) in [(1, 2), (3, 4)]]

main : ()
main =
  print "{FIRSTS | ?}"
  ()
```
