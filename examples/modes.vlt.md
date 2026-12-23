# Passing modes

A mode name glued to an operand with `@` says how the operand is passed. `@clone` is the
only one that allocates, and the only way a `.clone()` reaches the generated Rust;
`@shared` and `@unique` lend the operand as `&` and `&mut`; `@owned` passes it by value.
[Doc 94](<../docs/94 - 96 - Mode Inference.md>) is the design.

```voltaic
data Tally
  count u32

  bump : ()
  bump =
    count += 1
    ()

total : &[u32] -> u32
total xs = xs.iter ().sum ()

shout : String -> String
shout s = s.to_uppercase ()

main : ()
main =
  name = "voltaic".to_string ()
  copy = name@clone
  print "{name} {copy}"
  xs = [1, 2, 3]
  print "{total xs@shared}"
  mut t = Tally {
    count = 0,
  }
  t@unique.bump ()
  t@unique.bump ()
  print "{t.count}"
  print "{shout copy@owned}"
  ()
```
