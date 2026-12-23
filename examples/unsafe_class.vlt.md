# Unsafe classes

`unsafe class` and `unsafe instance` are Rust's `unsafe trait` and `unsafe impl`, with the
word in front of the declaration keyword as Rust puts it. An `unsafe class` is a promise
the compiler cannot check: here, that every byte of the type may be read as plain data. An
implementor makes that promise with `unsafe instance`, and rustc refuses an
implementation that leaves the word out.

```voltaic
data Rgb
  r u8
  g u8
  b u8

unsafe class Plain
  width : &Self -> usize

unsafe instance Plain Rgb
  width it = std::mem::size_of_val it

main : ()
main =
  colour = Rgb {
    r = 1,
    g = 2,
    b = 3,
  }
  println! \-> "{(colour.r + colour.g + colour.b)} in {(.width colour)} bytes"
  ()
```
