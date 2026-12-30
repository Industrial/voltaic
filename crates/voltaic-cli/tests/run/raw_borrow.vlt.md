# raw_borrow

Rust's raw borrow, `&raw const` and `&raw mut`: a pointer to a place with no
intermediate reference. `raw` is contextual after `&` and costs no keyword;
`&raw` followed by anything but `const` or `mut` still reads as `&` applied
to the name `raw`.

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
