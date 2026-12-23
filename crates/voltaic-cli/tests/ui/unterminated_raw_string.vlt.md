# An unterminated raw string

A raw string with no closing quote. Bound rather than interpolated, for the reason
`unterminated_string.vlt.md` records.

```voltaic
main : ()
main =
  s = r"hello
  ()
```
