# A literal outside its range

VLT0805: a literal outside its ranged type. Lattice compares the literal with the bounds
where it is written, without a solver.

```voltaic
data Percent = 0..=100

show : Percent -> u8
show p = p.get ()

main : ()
main =
  shown = show 150
  println! \-> "{shown}"
  ()
```
