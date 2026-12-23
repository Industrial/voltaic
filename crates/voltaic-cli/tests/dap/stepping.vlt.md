# stepping

The program `tests/dap.rs` debugs. The test names these lines by number, so
moving a line moves the test with it.

```voltaic
add : i32 -> i32 -> i32
add a b =
  sum = a + b
  sum

main : ()
main =
  x = 2

  y = add x 3
  total = (y + x : i32)
  z     = total * 2
  println! \-> "{z} {(z + 1 : i32)}"
  println! \-> "{total}"
  ()
```
