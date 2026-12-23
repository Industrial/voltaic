# format_spec_colon

Issue 581: an interpolation of a bare name followed by a Rust-style spec
(`{name:?}`, `{width:>4}`) passes the spec through to the format string.
It used to read `name:?` as an ascription and emit `let __vlt_t: ? = name`.

```voltaic
main : ()
main =
  name  = "hi"
  width = 5
  println! \-> "{name:?} [{width:>4}] {name}"
  ()
```
