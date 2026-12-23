# format_placeholders

#629. A string with an empty hole is a format string, and the arguments that
fill it follow as further `\->` arguments: `format! \-> "a {}" \-> x` is
`format!("a {}", x)`. A hole with a spec (`{:?}`, `{:>4}`) is the same.

```voltaic
main : ()
main =
  x     = 5
  pair  = (1, 2)
  plain = format! \-> "a {}" \-> x
  debug = format! \-> "{:?} and {}" \-> pair \-> x
  println! \-> "{plain}"
  println! \-> "{debug}"
  println! \-> "{} {:>3}|" \-> x \-> x
  ()
```
