# Propagation by default

A file `propagate` armed: it carries `@!voltaic::propagate`, `twice` propagates `parse a`
with no `?`, and `kept` keeps its `Result` with `~`. From 4.0 every file propagates, so the
attribute says nothing and `propagate_default` deletes it, with the blank line after it.

```voltaic
@!voltaic::propagate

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
