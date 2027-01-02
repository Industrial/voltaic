# A call of an ordinary function in a const

`double` calls a method, so #521 does not infer it `const fn`, and a const cannot call it.
A written `const` on its signature is retired, so the fix is a body inference accepts, or
the function in a `rust` block.

```voltaic
double : u32 -> u32
double n = n.wrapping_mul 2

FOUR : u32 = double 2

main : ()
main =
  print "{FOUR}"
  ()
```
