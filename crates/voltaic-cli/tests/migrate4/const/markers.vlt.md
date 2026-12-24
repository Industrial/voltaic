# Written const markers

`square` is private, pure and total, so its `const` is what inference gives and goes;
`digits` calls a method, so inference would not give it `const`, and its marker stays.
`const AREA : u32 = square 4` becomes `AREA : u32 = square 4`, which is the same `const`.

```voltaic
square : const u32 -> u32
square n = n * n

digits : const u32 -> u32
digits n = n.wrapping_mul 1

const AREA : u32 = square 4

main : ()
main =
  println! \-> "{AREA} {(digits 3)}"
  ()
```
