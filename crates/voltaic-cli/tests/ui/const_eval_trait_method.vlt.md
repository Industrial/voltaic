# A trait method in a const

`.max` on an integer is `Ord::max`, a trait method, which a const cannot call. Voltaic
refuses it before rustc's const evaluator would.

```voltaic
const LARGER : u32 = 3.max 4

main : ()
main =
  println! \-> "{LARGER}"
  ()
```
