# `par` in a const

`par` runs a comprehension on threads, and a const is evaluated by rustc while it
compiles, where there are none.

```voltaic
const SQUARES : [u32; 4] = par [i * i | i in 0..4]

main : ()
main =
  println! \-> "{SQUARES | ?}"
  ()
```
