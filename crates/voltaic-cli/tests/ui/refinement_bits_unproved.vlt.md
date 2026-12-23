# A bit-vector refinement the call does not establish

VLT0803: over eight bits `255.wrapping_add 1` is 0, so `bump 255` does not establish
`x.wrapping_add 1 > x`. Over the integers it would.

```voltaic
bump : u8 -> u8
bump (x where x.wrapping_add 1 > x) = x + 1

main : ()
main =
  println! \-> "{(bump 255)}"
  ()
```
