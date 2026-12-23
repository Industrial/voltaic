# chained_comparison

#147, run. A comparison chain reads as it does in mathematics: `0 <= i < n`
is `0 <= i && i < n`. A middle operand that is not a plain name or literal
is evaluated once, so each `probe` prints at most once, and a later operand
is not evaluated when an earlier comparison already failed.

```voltaic
probe : u32 -> u32
probe n =
  println! \-> "probe {n}"
  n

main : ()
main =
  i       = 3
  n       = 10
  inside  = 0 <= i < n
  outside = 0 <= 12 < n
  once    = 1 < probe 5 <= 5
  falling = 9 > probe 4 >= 4 > 1
  short   = 10 < probe 6 < probe 7
  println! \-> "{inside} {outside} {once} {falling} {short}"
  ()
```
