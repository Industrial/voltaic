# Adding a string

`add` is wrong on purpose: rustc rejects it, and the error must land on this
file's line, not on a line of the generated Rust.

```voltaic
add : i32 -> i32 -> i32
add a b = a + "x"
```

The entry point only has to exist.

```voltaic
main : ()
main =
  println! "{(add 1 2)}"
  ()
```
