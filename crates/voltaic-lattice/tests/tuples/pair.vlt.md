# Pair

A program for `tuples.rs`, which solves it with Lattice and checks the case its name gives: pair. The test concerns how a tuple expression and a written tuple type meet.

```voltaic
inc : u32 -> u32
inc n = n + 1

pair a b = (inc a, inc b)

nested a = ((inc a, true), 'c')

main : ()
main =
  println! \-> "{pair 1 2 | ?}"
  ()
```
