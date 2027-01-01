# mut_inferred_lent

#518, run, by the owner's ruling of 2027-01-01. A binding passed bare to a `&mut` parameter is
lent `&mut` by #514's inference (doc 141 §6), and taking `&mut` of it needs it `mut`: the
borrow pass records the binders it lends `&mut`, and the mutability inference reads that
record. `found` is only ever handed to `walk`, and `count` to `bump`, a parameter of
`tally`. `found` is written with its type, since #514 lends only an argument whose type
Lattice settled.

```voltaic
walk : &[u8] -> &mut Vec u8 -> bool -> ()
walk block found tail =
  | tail = found.extend block
  | _    = found.push 0

bump : &mut usize -> ()
bump n =
  *n += 1

tally : usize -> usize
tally count =
  bump count
  count

main =
  block          = [1, 2]
  found : Vec u8 = Vec.new!
  walk (&block) found true
  walk (&block) found false
  print "{found.len!} {(tally 4)}"
```
