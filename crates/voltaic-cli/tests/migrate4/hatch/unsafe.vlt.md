# Every construct the hatch moves

An `extern` block, a `union`, a `static`, an unsafe function, an unsafe class with its
instance, and unsafe blocks as a binding's value and as a body. The exported function keeps
its `extern "C"` marker and stays Voltaic.

```voltaic
extern "C"
  abs : i32 -> i32

@derive Clone Copy
union Word
  whole  u32
  halves u16

static LIMIT : u32 = 40

unsafe_double : unsafe u32 -> u32
unsafe_double n = n * 2

unsafe class Plain
  width : &Self -> usize

unsafe instance Plain Word
  width it = std::mem::size_of_val it

@unsafe no_mangle
pub exported : extern "C" i32 -> i32
exported n = n + 1

low_half : u32 -> u16
low_half n =
  w = Word {
    whole = n,
  }
  unsafe
    w.halves

read_through : *mut u8 -> u8
read_through p = unsafe
  *p

main : ()
main =
  doubled = unsafe
    unsafe_double LIMIT
  println! \-> "{doubled} {(low_half 65537)} {(exported 1)}"
  ()
```
