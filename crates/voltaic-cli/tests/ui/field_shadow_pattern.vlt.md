# A pattern binder named like a field

A guard row's `is` test binds names too. Matching an `Option` and calling what it holds
`limit`, inside a member of a record with a `limit` field, is refused with `VLT0302`
as a pattern binder (#516).

```voltaic
data Gauge
  level u32
  limit u32

  capped : Option u32 -> u32
  capped offered =
    | offered is Some limit = level.min limit
    | _                   = level

main : ()
main = ()
```
