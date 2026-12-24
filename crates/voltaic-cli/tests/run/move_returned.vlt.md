# move_returned

#519, run (doc 141 §8.2). A closure returned as an `impl Fn` escapes the call that built
it, and it only reads `n`, an `i32` it would otherwise take by reference, so the emitter
writes `move |x| x + n`. Nothing here is written `move`.

```voltaic
adder : i32 -> impl Fn(i32) -> i32
adder n = (x -> x + n)

main =
  add2 = adder 2
  print "{(add2 3)}"
```
