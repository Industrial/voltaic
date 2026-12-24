# A call of an ordinary function in a const

`double` calls a method, so #521 does not infer it `const fn`, and a const cannot call it. Writing
`double : const u32 -> u32` is the fix.

```voltaic
double : u32 -> u32
double n = n.wrapping_mul 2

const FOUR : u32 = double 2

main : ()
main =
  println! \-> "{FOUR}"
  ()
```
