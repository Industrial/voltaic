# `from` on a variant with two fields

`from` before a variant's field makes the variant a conversion: the emitter writes
`impl From<T>` for the one type it names
([doc 141 §3.6](<../../../../docs/141 - Names, Records and Declarations.md#36-diagnostics>)).
A variant with two fields has no single type to convert from, so it is `VLT0147`.

```voltaic
data ConfigError
  = Closed "closed"
  | Parse from String u32 "bad {0} at {1}"

main =
  print "{Closed}"
```
