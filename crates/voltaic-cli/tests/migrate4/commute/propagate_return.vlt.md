# Propagation before a `return` guard

`propagate` before `return` ([doc 141 §7.2](<../../../../../docs/141 - Names, Records and Declarations.md#72-return-culled-by-the-owners-ruling-of-2026-12-28>)):
the census that decides `return` is taken after #513's switch, so `return` reads a file that
already propagates. `propagate` arms the file and marks the call whose `?` is written with
`~`, and the `return` guard becomes the ladder's first row with the rest under `| _ =`;
neither edit reads the other's lines, so the order is the review's.

```voltaic
parse : &str -> Result i32 String
parse text =
  | text == "1" = Ok 1
  | _           = Err $ "bad".to_string ()

doubled : &str -> Result i32 String
doubled text =
  | text.is_empty () = return Ok 0
  n = parse text?
  Ok $ n * 2

main : ()
main =
  print "{(doubled "1" else 0)} {(doubled "x" else 0)}"
  ()
```
