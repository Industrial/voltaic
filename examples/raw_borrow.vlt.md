# Raw borrows

Rust's raw borrow, `&raw const` and `&raw mut`: a pointer to a place with no intermediate
reference. `raw` is contextual after `&` and costs no keyword; `&raw` followed by anything
but `const` or `mut` still reads as `&` applied to the name `raw`. Reading through the
pointer is `unsafe`.

```voltaic
read_back : u64 -> u64
read_back n =
  p = &raw const n
  v = unsafe
    *p
  v

through_mut : u64 -> u64
through_mut start =
  mut n = start
  p     = &raw mut n
  v = unsafe
    *p
  v + 1

main : ()
main =
  println! \-> "{(read_back 7)}"
  println! \-> "{(through_mut 41)}"
  ()
```
