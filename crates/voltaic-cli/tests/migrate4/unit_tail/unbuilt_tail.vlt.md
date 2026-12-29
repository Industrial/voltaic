# A file that does not build and has a `()` to delete

`Span` is named and never imported, so the file does not build, and `report` ends in a
`()` the rewrite would delete. With no Rust to hold the deletion to, `unit_tail` refuses.

```voltaic
start : Span -> u64
start s = s.0

report : ()
report =
  print "done"
  ()
```
