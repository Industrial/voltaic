# An instance of a class reached by a path

`dotted` before `headers`: `dotted` respells every `::` it can see, and `headers` then
moves the instance under its type. The syntax tree keeps the class's path as
`std::fmt::Display` however the source spelled it, so `headers` writes the header with `.`
itself; otherwise the one `::` in the migrated file would be the header it wrote, which the
compiler refuses. Either order writes the same text.

```voltaic
data Meters
  value f64

instance std::fmt::Display Meters
  fmt : &Self -> &mut std::fmt::Formatter '_ -> std::fmt::Result
  fmt it f = write! \-> f \-> "{it.value} m"

main =
  print "{(Meters value: 1.5)}"
```
