# The retired `extern` block, `unsafe class` and `unsafe` function

The other half of `retired_hatch_words.vlt.md`: the three 3.x items whose word #524 retired
([doc 141 §5.1](<../../../../docs/141 - Names, Records and Declarations.md#51-the-40-spelling>)).
An `extern "C"` block of imports, an `unsafe class` and a function whose signature says
`unsafe` are each `VLT0118` on the word, and `voltaic migrate` moves each into a `rust` block
item. `extern "C"` in an exported function's signature is not refused: it is the export
marker, read only before its ABI string.

```voltaic
extern "C"
  abs : i32 -> i32

unsafe class Plain
  width : &Self -> usize

doubled : unsafe u32 -> u32
doubled n = n * 2
```
