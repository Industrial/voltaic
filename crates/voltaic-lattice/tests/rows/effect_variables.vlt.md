# Effect variables

A program for `rows.rs`, which solves it with Lattice and checks the case its name gives: effect variables. The test concerns the effect rows Lattice infers from a program ([doc 93](<../../../../docs/93 - 95 - Effect Rows.md>)).

```voltaic
map_all : (u64 -> u64) -> Vec u64 -> Vec u64
map_all f xs = [f x | x in xs]

shout : u64 -> u64
shout n =
  println! \-> "{n}"
  n

quiet : u64 -> u64
quiet n = n + 1

loud_all : Vec u64 -> Vec u64
loud_all xs = map_all shout xs

quiet_all : Vec u64 -> Vec u64
quiet_all xs = map_all quiet xs

lambda_all : Vec u64 -> Vec u64
lambda_all xs = map_all (\n -> shout n) xs

passes_on : (u64 -> u64) -> Vec u64 -> Vec u64
passes_on g xs = map_all g xs

both : (u64 -> u64) -> (u64 -> u64) -> u64 -> u64
both f g n = g $ f n

checked : (u64 -> u64) -> Vec u64 -> Vec u64
checked f xs =
  println! \-> "checking"
  map_all f xs
```
