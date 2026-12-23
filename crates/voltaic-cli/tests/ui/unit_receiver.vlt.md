# A leading-dot method followed by a unit call

A leading-dot method takes its receiver last, and `s.trim ()` after it is two arguments,
`s.trim` and `()`. That used to transpile, to `().trim_start_matches(['&', '*'], s.trim)`,
which only rustc refused and in terms of a call nobody wrote. The parser refuses a `()`
receiver and names both spellings that say what was meant.

```voltaic
bare : &str -> &str
bare s = .trim_start_matches ['&', '*'] s.trim ()
```
