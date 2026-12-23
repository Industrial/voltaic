# mode_ascription

Doc 86 §6.5 and plan 96 leaf 5: `@` ascribes a mode to the operand it is
glued to. `@clone` is the only mode that allocates, and it is the only way
a `.clone()` reaches the generated Rust; `@shared` and `@unique` lend the
operand as `&` and `&mut`; `@owned` passes it by value and only pins it.
A spaced `x @ p` is still a binding pattern and a bare `@name` is still
`self.name`; only the four mode names glued to an operand are ascriptions.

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
  println! \-> "{name} {copy}"
  xs = [1, 2, 3]
  println! \-> "{total xs@shared}"
  mut t = Tally {
    count = 0,
  }
  t@unique.bump ()
  t@unique.bump ()
  println! \-> "{t.count}"
  println! \-> "{shout copy@owned}"
  ()
```
