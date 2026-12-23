# A signature hole the body cannot fill

A `_` in a written signature is a hole Lattice fills from the body. Nothing here says what
`x` is, so the hole stays open, and rustc would refuse a `_` in a function signature
(E0121): VLT0168.

```voltaic
loose : _ -> u32
loose x = 3

main : ()
main = println! \-> "{(loose 1)}"
```
