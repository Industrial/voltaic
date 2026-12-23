# Locals inside an evaluable binding

`scaled` binds two locals before its result, under a constant `base`. `evaluate.rs` asks for the inner values of those locals, and checks that the server evaluates the function with probe arguments and shows each local's value on its line.

```voltaic
base : i32
base = 40

scaled : i32 -> i32
scaled n =
  answer  = base + 2
  shifted = answer + n
  shifted * 2

main : ()
main =
  println! \-> "{(scaled 1)}"
  ()
```
