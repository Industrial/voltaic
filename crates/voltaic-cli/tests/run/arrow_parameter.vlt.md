# arrow_parameter

#113, run. A parameter written as an arrow, `(u8 -> u8)`, is not a Rust
type; it is emitted as `impl Fn(u8) -> u8`, which takes a named function and
a capturing closure alike.

```voltaic
apply : (u8 -> u8) -> u8 -> u8
apply f x = f x

twice : (u8 -> u8) -> u8 -> u8
twice f x = f $ f x

bump : u8 -> u8
bump n = n + 1

main : ()
main =
  offset = 10
  println! \-> "{apply bump 1} {twice (\n -> n + offset) 1}"
  ()
```
