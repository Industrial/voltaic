# Exporting a function to C, in the 4.0 spelling

The Voltaic 4 spelling of [`extern_export`](extern_export.vlt.md). `extern "C"` in a
signature stays: it is a contextual marker, read only when a string literal follows it, and
it gives the function the C ABI with its body still in Voltaic, since nothing in an exported
function is unsafe. `@unsafe no_mangle` is an attribute and keeps the symbol's name so a C
caller can find it. What does move is everything `unsafe`: an `unsafe extern "C"` function
and the `unsafe` block that calls it are written in `rust` blocks, at item and expression
position. [Doc 141 §5](<../docs/141 - Names, Records and Declarations.md#5-524--union-extern-static-move-to-the-rust-block-and-unsafe-q18>)
is the design.

```voltaic
@unsafe no_mangle
pub voltaic_increment : extern "C" i32 -> i32
voltaic_increment n = n + 1

rust """
  unsafe extern "C" fn halve(n: u32) -> u32 {{
      n / 2
  }}
"""

main : ()
main =
  println! \-> "{(voltaic_increment 41)}"
  h = rust
    unsafe { halve(84) }
  println! \-> "{h}"
  ()
```
