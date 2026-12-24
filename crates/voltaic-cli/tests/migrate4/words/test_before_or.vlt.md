# A pattern test before `||` is bracketed

Step 2 of the `words` rewrite: after `is`, `or` continues the pattern, so a test on the
left of `||` is bracketed before the `||` becomes `or`. The emitter unwraps a bracketed
test, so the Rust is byte-identical. A test after `&&` is the only part bracketed.

```voltaic
main : ()
main =
  head : Option u8 = None
  s                = 3
  either           = head is None || s > 2
  later            = s > 1 && head is Some 0 || s == 3
  print "{either} {later}"
  ()
```
