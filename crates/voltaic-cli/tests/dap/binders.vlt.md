# binders

The program `tests/dap.rs` debugs for the compiler's own binders. `add 1`
is one argument short, so it becomes a closure over a `__vlt_1`, and a
breakpoint on that line stops inside the closure, where `__vlt_1` is the
only local. The test names these lines by number.

```voltaic
add : i32 -> i32 -> i32
add a b = a + b

main : ()
main =
  inc = add 1
  six = inc 5
  println! \-> "{six}"
  ()
```
