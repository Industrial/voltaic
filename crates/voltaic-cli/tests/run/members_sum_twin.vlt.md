# members_sum_twin

Receiver equations for members_sum.vlt.

```voltaic
data Shape
  = Circle u32
  | Square u32

sides : &Self -> u32
sides (it Shape) =
  | it is Circle _ = 0
  | _              = 4

scaled : &Self -> u32 -> u32
scaled (it Shape) n =
  | it is Circle r = r * n
  | it is Square s = s * n * n

size : &Self -> u32
size (it Shape) =
  | it is Circle r = r + 0
  | it is Square s = s + 0

data Light
  = Red
  | Green

code : &Self -> u32
code (it Light) =
  | it is Red = 1
  | _         = 2

main : ()
main =
  a = Circle 2
  b = Square 3
  println! \-> "{a.sides ()} {b.sides ()} {a.size ()} {b.size ()} {a.scaled 2} {b.scaled 3}"
  println! \-> "{Red.code ()} {Green.code ()}"
  ()
```
