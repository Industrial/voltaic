# A named fold step in a const

A fold's step is written in place as a lambda, which Voltaic lowers to a loop. A named
step would be a closure call at run time, which a const cannot make.

```voltaic
add : const u32 -> u32 -> u32
add a b = a + b

const SUM : u32 = (0..4).fold 0 add

main : ()
main =
  println! \-> "{SUM}"
  ()
```
