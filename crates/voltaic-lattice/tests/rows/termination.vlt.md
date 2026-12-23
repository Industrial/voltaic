# Termination

A program for `rows.rs`, which solves it with Lattice and checks the case its name gives: termination. The test concerns the effect rows Lattice infers from a program ([doc 93](<../../../../docs/93 - 95 - Effect Rows.md>)).

```voltaic
data Tree
  = Leaf
  | Node (Box Tree) u64 (Box Tree)

total : &Tree -> u64
total (Node left value right) = total left + *value + total right
total _ = 0

mixed : &Tree -> u64 -> u64
mixed tree n =
  | tree is Node left _ _ && n > 0 = mixed left n + mixed tree (n - 1)
  | _                              = n

countdown : u64 -> u64
countdown n =
  | n == 0 = 0
  | _      = countdown $ n - 1

ping : u64 -> u64
ping n =
  | n == 0 = 0
  | _      = pong $ n - 1

pong : u64 -> u64
pong n = ping n

spins : u64 -> u64
spins n =
  mut i = 0
  loop
    | i == n =
      break
    i += 1
  i

sums : Vec u64 -> u64
sums xs =
  mut it = xs.iter ()
  loop
    Some x = it.next () else break
    println! \-> "{x}"
  0

forever : Vec u64 -> u64
forever xs =
  mut it = xs.iter ().cycle ()
  loop
    Some x = it.next () else break
    println! \-> "{x}"
  0

caller : u64 -> u64
caller n = countdown n
```
