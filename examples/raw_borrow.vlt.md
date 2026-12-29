# Raw borrows

Rust's raw borrow, `&raw const` and `&raw mut`: a pointer to a place with no intermediate
reference. Taking one is safe Voltaic, and `raw` is contextual after `&`, so it costs no
keyword. Reading through the pointer is `unsafe`, which is a `rust` expression with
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

main =
  print "{(read_back 7)}"
  print "{(through_mut 41)}"
```
