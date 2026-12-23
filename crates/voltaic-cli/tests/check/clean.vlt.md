# clean

A program rustc accepts. `voltaic check` must print nothing and exit zero.

```voltaic
add : i32 -> i32 -> i32
add a b = a + b

main : ()
main =
  println! \-> "{(add 1 2)}"
  ()
```
