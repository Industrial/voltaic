# The retired `fn(…)` and `Fn(…)` types

A function type is an arrow in Voltaic 4 (#525): `(i32 -> i32)`, and `fn (i32 -> i32)`
for a pointer. The Rust spellings are `VLT0118`, and `voltaic migrate` respells them.

```voltaic
pointer : fn(i32) -> i32
pointer = x -> x + 1

applied : impl Fn(i32) -> i32 -> i32
applied f = f 1
```
