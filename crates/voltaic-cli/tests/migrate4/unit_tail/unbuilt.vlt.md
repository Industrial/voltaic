# A file that does not build and has no `()` to delete

`Span` is named and never imported, so the file does not build. It has no `()` tail and
no `: ()` signature, so `unit_tail` has nothing to propose and passes it through unchanged
rather than refusing it for a deletion it never made.

```voltaic
start : Span -> u64
start s = s.0
```
