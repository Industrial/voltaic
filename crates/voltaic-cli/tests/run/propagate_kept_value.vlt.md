# propagate_kept_value

#513 (doc 140 §7.1): under `@!voltaic::propagate` a call whose value goes where a `Result`
is expected keeps the `Result`. `describe (parse a)` passes it to a parameter typed
`Result i32 String`, `held : Result i32 String = parse a` ascribes it, and
`parse a is Ok _` tests it; none of the three is propagated. `n = parse a` is a fresh
binding used as the payload, and is.

```voltaic
@!voltaic::propagate

parse : &str -> Result i32 String
parse text =
  | text == "1" = Ok 1
  | _           = Err $ "bad".to_string ()

describe : Result i32 String -> String
describe (Ok n) = format "ok {n}"
describe _      = "err".to_string ()

both : &str -> Result String String
both a =
  shown = describe $ parse a
  held : Result i32 String = parse a
  tested = parse a is Ok _
  n = parse a
  Ok $ format "{shown} {(held.is_ok ())} {tested} {n}"

main =
  print "{(describe (parse "x"))}"
  print "{(both "1" else "no".to_string ())}"
  print "{(both "x" else "no".to_string ())}"
```
