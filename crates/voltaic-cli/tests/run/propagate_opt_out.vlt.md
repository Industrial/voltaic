# propagate_opt_out

#332 PR 2b, run, and #513 (doc 140 §7.1): errors propagate by default, so a call whose
`Result` is kept as a value is written with `~`, and stays a `Result` with no `?` added.
A fresh binding is read as the payload, so without the `~` the binding here would
propagate.

```voltaic
parse : &str -> Result i32 String
parse text =
  | text == "1" = Ok 1
  | _           = Err $ "bad".to_string ()

kept : &str -> Result i32 String
kept a =
  r = ~parse a
  r

main : ()
main =
  println! \-> "{(kept "1" else 0)} {(kept "x" else 0)}"
  ()
```
