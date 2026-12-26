# A raw pointer read

`read_back` reads through the pointer with `*p`, which moves into a `rust` block with no
other change. `read_method` calls a method on the pointer instead, and Lattice, which
cannot see into a `rust` block, holds a local whose method is called there to be possibly
mutated: `q` is declared `mut` after the move. That is the rewrite's one named difference.

```voltaic
read_back : u64 -> u64
read_back n =
  p = &raw const n
  v = rust
    unsafe { *p }
  v

read_method : u64 -> u64
read_method n =
  q = &raw const n
  v = rust
    unsafe { q.read() }
  v

main : ()
main =
  println! \-> "{(read_back 7)} {(read_method 8)}"
  ()
```
