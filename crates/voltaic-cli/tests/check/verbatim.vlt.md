# verbatim

A type error on a line the emitter copies verbatim, so rustc's column shifts
cleanly and `voltaic check` points at the exact character: the `+` at line 5,
column 13 below. Keep this header three lines long — `check.rs` asserts 5:13.

```voltaic
add : i32 -> i32 -> i32
add a b = a + "x"

main : ()
main =
  println! \-> "{(add 1 2)}"
  ()
```
