# A `par` body calling a parameter

A function passed in as a parameter carries its caller's row, which is not known where the
`par` is written, so the body is refused.

```voltaic
mapped : impl Fn(u32) -> u32 + Sync -> Vec u32 -> Vec u32
mapped f xs = par [f x | x in xs]

main : ()
main =
  doubled = mapped (\x -> x * 2) (vec! \-> 1 \-> 2 \-> 3)
  println! \-> "{(.len doubled)}"
  ()
```
