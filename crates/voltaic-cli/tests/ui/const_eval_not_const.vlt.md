# A call of an ordinary function in a const

`double` is an ordinary function, not a `const fn`, so a const cannot call it. Writing
`double : const u32 -> u32` is the fix.

```voltaic
double : u32 -> u32
double n = n * 2

const FOUR : u32 = double 2

main : ()
main =
  println! \-> "{FOUR}"
  ()
```
