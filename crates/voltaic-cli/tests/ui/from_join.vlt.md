# A `?` with no `From` conversion

`load` declares its error as `LoadError`, and its `?` raises a `ParseError`, which
`LoadError` has no `From` for. rustc would say E0277 at the generated `?`; this says it at
the `.vlt`, naming both types. `ParseError` converts into `ReadError` through its `from`
row, so `read` is fine.

```voltaic
errors ParseError
  Empty  "empty"

errors LoadError
  Missing  "missing"

errors ReadError
  from ParseError as Parse  "parse: {0}"

parse : &str -> Result u8 ParseError
parse s = s.parse ().map_err (\_ -> ParseError::Empty)

load : &str -> Result u8 LoadError
load s =
  n = (parse s)?
  Ok n

read : &str -> Result u8 ReadError
read s =
  n = (parse s)?
  Ok n

main : ()
main =
  println! \-> "{(.is_ok (load "1"))} {(.is_ok (read "1"))}"
  ()
```
