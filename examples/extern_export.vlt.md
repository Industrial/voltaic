# Exporting a function to C

`extern "C"` in a function's signature gives it the C ABI, so C can call it. The ABI is a
marker after the `:`, after `const`, `async` and `unsafe`, in the order Rust's function
qualifiers take. `@unsafe no_mangle` keeps the symbol's name so a C caller can find it;
attributes pass through as for any other item. An `extern` block is the other direction,
foreign functions declared for Voltaic to call.

```voltaic
@unsafe no_mangle
pub voltaic_increment : extern "C" i32 -> i32
voltaic_increment n = n + 1

halve : unsafe extern "C" u32 -> u32
halve n = n / 2

main : ()
main =
  println! \-> "{(voltaic_increment 41)}"
  h = unsafe
    halve 84
  println! \-> "{h}"
  ()
```
