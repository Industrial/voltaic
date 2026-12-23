# A `match` expression

`match x` with arms under it. `match` is not a keyword; the hint points at pattern rows.

```voltaic
main : ()
main =
  x = Some 3
  match x
    Some n -> print "{n}"
    None -> print "none"
  ()
```
