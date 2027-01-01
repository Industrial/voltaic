# A first item with a doc of its own

The page's first block is empty, as `synonym` leaves one when it writes out the only
declaration a block held, so the first code line is `twice`, and the prose above it is
`twice`'s doc. The attribute written straight above `twice` would part the doc from it and
the Rust would write it as a plain comment, so it goes above the first code line that
nothing documents, `parse`.

```voltaic
```

`twice` adds a parsed number to itself, propagating the failure with a written `?`. `kept`
binds a `Result` and tests it, which rustc accepts only read as 3.x, so the file is armed.

```voltaic
twice : &str -> Result i32 String
twice a =
  x = parse a
  Ok $ x * 2

@!voltaic::propagate

parse : &str -> Result i32 String
parse text =
  | text == "1" = Ok 1
  | _           = Err $ "bad".to_string ()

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
