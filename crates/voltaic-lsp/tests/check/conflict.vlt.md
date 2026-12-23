# A document Lattice and rustc both reject

`f` is declared to return `bool` but its body is `n + 1`. `check.rs` checks that Lattice publishes its conflict `VLT1004` first and that rustc's `E0308` follows, with the conflict still standing.

```voltaic
f : u64 -> bool
f n = n + 1

main : ()
main =
  println! \-> "{(f 1)}"
  ()
```
