# A file that already relies on propagation by default

`widened` binds `n` to a fallible call and adds one to it, which only builds when the call
propagates: the file was written after #513, with no `@!voltaic::propagate`. Read as 3.x
read it, rustc rejects it, and armed it builds, so `propagate` writes no `~`, which in 4.0
would stop the propagation the file relies on, and reports the file for review (#785).

```voltaic
parse_one : &str -> Result usize String
parse_one text =
  | text == "ok" = Ok 1
  | _            = Err $ "bad".to_string ()

widened : Result usize String
widened =
  n = parse_one "ok"
  Ok $ n + 1

main : ()
main =
  | widened is Ok n = println! \-> "{n}"
  | _               = ()
  ()
```
