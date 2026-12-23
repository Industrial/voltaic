# Inferred signatures

A definition may omit its signature, and Lattice infers it. Each definition here reaches a
written type: `scaled` is annotated, so `doubled` learns `u64 -> u64` from the call alone,
and `quadrupled` from `doubled`. An unsigned definition that reaches no written type
anywhere is not inferable, as rustc too would need an annotation to break the cycle.
`voltaic sig` prints what was inferred.
[Doc 97 §4](<../docs/97 - 99 - The Surface Contraction.md>) is the design.

```voltaic
scaled : u64 -> u64
scaled n = n * 2

doubled n = scaled n

quadrupled n = doubled $ doubled n

main : ()
main =
  println! \-> "{(quadrupled 3)}"
  ()
```
