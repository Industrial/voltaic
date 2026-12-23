# An ambiguous name

`Span` is exported by three of the crates this fixture can see, and the file imports
none of them, so the name alone does not say which is meant. The compiler refuses
with `VLT0501` and lists the candidates.

```voltaic
start : Span -> u64
start s = s.0
```
