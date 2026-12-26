# error_from

#522 (doc 141 §3.1): `errors` merges into `data`. A `data` whose variants end in their
message is an error type, and `from` before a variant's one field gives the `From`
conversion that lets a failure of that type propagate into it. `@repr transparent` above a
one-field `data` is the layout promise `newtype` made, written where `newtype` wrote it.
The file opens with `@!voltaic::propagate`, so `parsed` propagates `ParseIntError` with
no `?`, through the generated `From`.

```voltaic
@!voltaic::propagate

@repr transparent
data Meters f64

data ConfigError
  = Missing String "missing key: {0}"
  | Closed "closed"
  | Parse from std.num.ParseIntError "not a number: {0}"

parsed : &str -> Result u32 ConfigError
parsed raw = Ok n
  where
    n = raw.parse ()

shown : Result u32 ConfigError -> String
shown r =
  | r is Ok n  = format! \-> "ok {n}"
  | r is Err e = format! \-> "{e}"

main =
  m = Meters 2.5
  print "{m.0}"
  print "{shown (parsed "12")}"
  print "{shown (parsed "nope")}"
  print "{Missing (String::from "root")} {Closed}"
```
