# A closure value in a const

A closure is a value a const cannot call. The one lambda a const takes is a fold's step,
which Voltaic writes as the body of a loop.

```voltaic
const THREE : u32 = (\x -> x + 1) 2

main : ()
main =
  println! \-> "{THREE}"
  ()
```
