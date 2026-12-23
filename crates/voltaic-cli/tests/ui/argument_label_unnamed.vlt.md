# A label on an unnamed position

A position has a name only when every equation binds it with the same plain identifier.
`pick`'s first position is a pattern, so it has none.

```voltaic
pick : Option u64 -> u64 -> u64
pick None fallback = fallback
pick (Some n) fallback = n

main : ()
main =
  chosen = pick choice: None fallback: 3
  println! \-> "{chosen}"
  ()
```
