# A typed function

A typed function, a call, and a line of output. It prints 30, computed by rustc.

```voltaic
add : i32 -> i32 -> i32
add a b = a + b

main : ()
main =
  println! \-> "{(add 10 20)}"
  ()
```
