# Unsafe classes, in the 4.0 spelling

The Voltaic 4 spelling of [`unsafe_class`](unsafe_class.vlt.md). `unsafe` is not a word in
Voltaic 4, so Rust's `unsafe trait` and `unsafe impl` are written in a `rust` block, and the
`data` they are about stays Voltaic. The promise is the same: every byte of the type may be
read as plain data, which the compiler cannot check, and rustc refuses an implementation
that leaves the word out. A method of the trait is still called from Voltaic.
[Doc 141 §5](<../docs/141 - Names, Records and Declarations.md#5-524--union-extern-static-move-to-the-rust-block-and-unsafe-q18>)
is the design.

```voltaic
data Rgb
  r u8
  g u8
  b u8

rust """
  unsafe trait Plain {{
      fn width(&self) -> usize;
  }}

  unsafe impl Plain for Rgb {{
      fn width(&self) -> usize {{
          std::mem::size_of_val(self)
      }}
  }}
"""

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
