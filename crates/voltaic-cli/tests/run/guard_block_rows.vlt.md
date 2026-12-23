# guard_block_rows

A guard row whose body is an indented block, followed by more rows, in a
function's guard list and in a ladder. Until Industrial/voltaic#194 the
next row's `|` was read as bitwise or on the block, and the row after a
block was VLT0101. Each branch prints, so a row lowered to the wrong arm
prints the wrong number.

```voltaic
classify : u32 -> u32
classify n
  | n > 100 =
    m = n - 100
    m * 2
  | n > 10  =
    m = n + 1
    m * 3
  | _       = 0

grade : u32 -> u32
grade n =
  r =
    | n > 100 =
      m = n - 100
      m * 2
    | n > 10  = n + 1
    | _       = 0
  r

main : ()
main =
  println! \-> "{(classify 150)}"
  println! \-> "{(classify 20)}"
  println! \-> "{(classify 5)}"
  println! \-> "{(grade 150)}"
  println! \-> "{(grade 20)}"
  println! \-> "{(grade 5)}"
  ()
```
