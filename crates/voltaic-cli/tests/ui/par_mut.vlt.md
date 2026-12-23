# A `par` body that writes through `mut`

A `par` body that writes through `mut` is refused, because the workers would write at
once.

```voltaic
counted : u32 -> u32
counted n =
  mut c = n
  c += 1
  c

main : ()
main =
  bumped = par [counted n | n in 1..5]
  println! \-> "{(.len bumped)}"
  ()
```
