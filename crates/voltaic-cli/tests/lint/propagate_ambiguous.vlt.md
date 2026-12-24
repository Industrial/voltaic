# propagate_ambiguous

#513 (doc 140 §7.1, §7.3): a propagated call whose value goes where either the `Result` or
its payload would fit is `VLT0717`, a warning in the window. `n` is used only in a `{n:?}`
hole, and `parse a` is passed straight to `assert_eq!`; 3.x propagates both, and so does
this file, but the flip will refuse them. `shown` uses its value as the payload and is
silent.

```voltaic
@!voltaic::propagate

parse : &str -> Result i32 String
parse text =
  | text == "1" = Ok 1
  | _           = Err $ "bad".to_string ()

show : &str -> Result () String
show a =
  n = parse a
  print "{n:?}"
  assert_eq! \-> parse a \-> 1
  shown = parse a
  print "{shown}"
  Ok ()

main =
  print "{((show "1").is_ok ())}"
```
