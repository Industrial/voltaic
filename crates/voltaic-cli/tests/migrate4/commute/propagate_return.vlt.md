# Propagation before a `return` guard

`propagate` before `return` ([doc 141 §7.2](<../../../../../docs/141 - Names, Records and Declarations.md#72-return-culled-by-the-owners-ruling-of-2026-12-28>)):
the census that decides `return` is taken after #513's switch, so `return` reads a file that
already propagates. `propagate` arms the file, drops the `?` written on `(parse text)?` and
marks with `~` the call `kept` binds and tests, and the `return` guard becomes the ladder's
first row with the rest under `| _ =`; neither edit reads the other's lines, so the order is
the review's. `kept`'s test is also what tells `propagate` the file is 3.x source: rustc
accepts it only read as 3.x.

```voltaic
parse : &str -> Result i32 String
parse text =
  | text == "1" = Ok 1
  | _           = Err $ "bad".to_string ()

doubled : &str -> Result i32 String
doubled text =
  | text.is_empty () = return Ok 0
  n = (parse text)?
  Ok $ n * 2

kept : &str -> Result i32 String
kept a =
  r = parse a
  | r is Ok v = Ok $ v + 100
  | _         = Err $ "kept an error".to_string ()

main : ()
main =
  print "{(doubled "1" else 0)} {(doubled "x" else 0)} {(kept "x" else 0)}"
  ()
```
