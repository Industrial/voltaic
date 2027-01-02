# The removed `instance given` header

`instance given <T: Clone, U> (Pair T U)` is an inherent block with a bound. The
`instance` header is removed in Voltaic 4 (#523), with the `given` list it carries, and a
`Self` block under `data Pair` takes no clause, so this block has no Voltaic 4 spelling: it
is written in a `rust` block. `VLT0118`, once, at the header's first word.

```voltaic
data Pair
  first  t
  second u

instance given <T: Clone, U> (Pair T U)
  left : &Self -> T
  left it = it.first.clone!

main =
  p = Pair first: 1 second: "x"
  print "{(.left p)}"
```
