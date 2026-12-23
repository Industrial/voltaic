# A via-derive on two fields

A via-derive builds its wrapper around the declaration's one field, so a `data` with two
fields does not qualify.

```voltaic
import std::cmp::Reverse

@derive PartialEq Eq PartialOrd Ord via Reverse
data Span
  start u32
  end   u32

main : ()
main =
  s = Span {
    start = 1,
    end = 2,
  }
  println! \-> "{s.start} {s.end}"
  ()
```
