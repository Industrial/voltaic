# text_parameter

VLT0811: `--kani` writes an arbitrary value for every parameter of an
exported function, and it has none for a `&str`: text has no bounded
arbitrary value the harness could name.

```voltaic
pub repeated : &str -> usize -> usize
repeated text (n where n < 100) = text.len () * n

main : ()
main =
  println! \-> "{(repeated "abc" 2)}"
  ()
```
