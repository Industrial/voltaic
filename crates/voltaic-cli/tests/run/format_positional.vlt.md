# format_positional

#636. A hole holding a bare integer is Rust's positional placeholder when
the format string is followed by `\->` arguments that its `{}` holes do not
use up: `format! \-> "{1}-{0}" \-> a \-> b` is `format!("{1}-{0}", a, b)`.
That program was a rustc error before (*argument never used*). With no such
argument the hole is still the expression, so `println! \-> "{1}"` prints 1.

```voltaic
main =
  low   = 3
  high  = 9
  range = format "{0}..{1} ({0} first)" low high
  print "{range}"
  print "{1:>3}|{0:?}" "s" high
  print "{low + 1} then {0} then {high}" low
  print "{1}"
  print "{0} {}" high
```
