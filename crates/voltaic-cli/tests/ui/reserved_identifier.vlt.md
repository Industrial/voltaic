# A reserved identifier

Names beginning `__vlt_` are reserved for the ones the compiler generates, so a parameter
may not take one: `VLT0301`.

```voltaic
total : i32 -> i32
total __vlt_x = __vlt_x + 1

main : ()
main =
  println! \-> "{total 1}"
```
