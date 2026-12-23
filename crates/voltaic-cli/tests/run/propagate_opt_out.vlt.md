# propagate_opt_out

#332 PR 2b, run. Without `#![voltaic::propagate]` the rule is unchanged: a
call kept as a value stays a Result, with no `?` added.

```voltaic
parse : &str -> Result i32 String
parse text =
  | text == "1" = Ok 1
  | _           = Err $ "bad".to_string ()

kept : &str -> Result i32 String
kept a =
  r = parse a
  r

main : ()
main =
  println! \-> "{(kept "1" else 0)} {(kept "x" else 0)}"
  ()
```
