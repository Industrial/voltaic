# propagate_attribute

#513 (doc 140 §7.5): errors propagate by default, so `@!voltaic::propagate` says nothing,
and it is the retired spelling `VLT0118`, with `voltaic migrate --only propagate_default`
in the help. It is a warning while the crates the frozen g2 seed compiles still carry it.
`twice` propagates `parse a` with or without it.

```voltaic
@!voltaic::propagate

parse : &str -> Result i32 String
parse text =
  | text == "1" = Ok 1
  | _           = Err $ "bad".to_string ()

twice : &str -> Result i32 String
twice a =
  n = parse a
  Ok $ n * 2

main : ()
main =
  println! \-> "{(twice "1" else 0)}"
  ()
```
