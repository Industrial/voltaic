# Raw borrows, in the 4.0 spelling

The Voltaic 4 spelling of [`raw_borrow`](raw_borrow.vlt.md). Taking a raw borrow is safe
and stays Voltaic: `&raw const` and `&raw mut`, with `raw` contextual after `&`. Reading
through the pointer is `unsafe`, and in Voltaic 4 that is a `rust` expression with
`unsafe { … }` as its indented body.
[Doc 141 §5](<../docs/141 - Names, Records and Declarations.md#5-524--union-extern-static-move-to-the-rust-block-and-unsafe-q18>)
is the design.

```voltaic
read_back : u64 -> u64
read_back n =
  p = &raw const n
  v = rust
    unsafe { *p }
  v

through_mut : u64 -> u64
through_mut start =
  mut n = start
  p     = &raw mut n
  v = rust
    unsafe { *p }
  v + 1

main : ()
main =
  println! \-> "{(read_back 7)}"
  println! \-> "{(through_mut 41)}"
  ()
```
