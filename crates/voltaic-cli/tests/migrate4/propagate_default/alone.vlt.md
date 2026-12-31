# The attribute alone in its block

A 3.x page often opens with `@!voltaic::propagate` in a code block of its own, as
`examples/fallible.vlt.md` did at 3.1.0. On the page's translation the block's closing fence
is a blank line, so the blank line after the attribute is not the file's to delete:
`propagate_default` deletes the attribute's line alone and leaves the block empty.

```voltaic
@!voltaic::propagate
```

`twice` propagates `parse a` with no `?`, and `kept` keeps its `Result` with `~`.

```voltaic
parse : &str -> Result i32 String
parse text =
  | text == "1" = Ok 1
  | _           = Err $ "bad".to_string ()

twice : &str -> Result i32 String
twice a =
  x = parse a
  Ok $ x * 2

kept : &str -> Result i32 String
kept a =
  r = ~parse a
  | r is Ok v = Ok $ v + 100
  | _         = Err $ "kept an error".to_string ()

main : ()
main =
  println! \-> "{(twice "1" else 0)} {(kept "x" else 0)}"
  ()
```
