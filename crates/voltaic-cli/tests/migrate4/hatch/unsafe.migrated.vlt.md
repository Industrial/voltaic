# Every construct the hatch moves

An `extern` block, a `union`, a `static`, an unsafe function, an unsafe class with its
instance, and unsafe blocks as a binding's value and as a body. The exported function keeps
its `extern "C"` marker and stays Voltaic.

```voltaic
rust """
  unsafe extern "C" {{
      fn abs(__vlt_a0: i32) -> i32;
  }}
"""

rust """
  #[derive(Clone, Copy)]
  union Word {{
      whole: u32,
      halves: u16,
  }}
"""

rust """
  static LIMIT: u32 = 40;
"""

rust """
  unsafe fn unsafe_double(n: u32) -> u32 {{
      n * 2
  }}
"""

rust """
  unsafe trait Plain {{
      fn width(&self) -> usize;
  }}
"""

rust """
  unsafe impl Plain for Word {{
      fn width(&self) -> usize {{
          std::mem::size_of_val(self)
      }}
  }}
"""

@unsafe no_mangle
pub exported : extern "C" i32 -> i32
exported n = n + 1

low_half : u32 -> u16
low_half n =
  w = Word {
    whole = n,
  }
  rust
    unsafe { w.halves }

read_through : *mut u8 -> u8
read_through p = rust
  unsafe { *p }

main : ()
main =
  doubled = rust
    unsafe { unsafe_double(LIMIT) }
  println! \-> "{doubled} {(low_half 65537)} {(exported 1)}"
  ()
```
