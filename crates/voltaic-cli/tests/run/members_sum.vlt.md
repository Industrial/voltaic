# members_sum

Members under a sum type (#320): after the variants, one level in. The
receiver is `self`, as in members_sum_twin.vlt, which must emit the same Rust.

```voltaic
data Shape
  = Circle u32
  | Square u32

  sides : u32
  sides =
    | it is Circle _ = 0
    | _                = 4

  scaled : u32 -> u32
  scaled n =
    | it is Circle r = r * n
    | it is Square s = s * n * n

  size : u32
  size =
    | it is Circle r = r + 0
    | it is Square s = s + 0

data Light
  = Red
  | Green

  code : u32
  code =
    | it is Red = 1
    | _           = 2

main : ()
main =
  a = Circle 2
  b = Square 3
  println! \-> "{a.sides ()} {b.sides ()} {a.size ()} {b.size ()} {a.scaled 2} {b.scaled 3}"
  println! \-> "{Red.code ()} {Green.code ()}"
  ()
```
