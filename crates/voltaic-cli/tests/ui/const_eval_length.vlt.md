# A const comprehension of the wrong length

The comprehension yields three elements and the array holds four, which Voltaic can count
before rustc runs.

```voltaic
const SMALL : [u32; 4] = [i * 2 | i in 0..3]

main : ()
main =
  println! \-> "{SMALL | ?}"
  ()
```
