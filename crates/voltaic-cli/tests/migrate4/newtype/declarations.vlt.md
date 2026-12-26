# The declarations the `newtype` rewrite merges into `data`

Each declaration below is spelled as 3.x wrote it: two `newtype`s, one public with a public
field and an attribute already above it, and an `errors` block with a conversion row. The
rewrite writes each as the `data` of [doc 141 §3](<../../../../../docs/141 - Names, Records and Declarations.md#35-the-migrator-rewrite>),
and the Rust it emits does not change.

```voltaic
newtype Meters = Meters f64

@derive Debug
pub newtype Qid = Qid (pub u64)

errors ConfigError
  Missing String                         "missing key: {0}"
  Closed                                 "closed"
  from std::num::ParseIntError as Parse  "not a number: {0}"

main : ()
main =
  println! \-> "{(Meters 1.5).0} {(Qid 3).0} {Closed}"
  ()
```
