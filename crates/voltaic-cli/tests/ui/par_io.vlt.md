# A `par` body that performs io

A `par` body runs on several threads, so its row may hold only `panic`. `announce` prints,
so its row is `io`, and the body is refused.

```voltaic
announce : u32 -> u32
announce n =
  println! \-> "{n}"
  n

main : ()
main =
  echoed = par [announce n | n in 1..5]
  println! \-> "{(.len echoed)}"
  ()
```
