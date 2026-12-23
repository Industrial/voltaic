# A generator pattern without `in`

A generator is a pattern, then `in`, then a source. A constructor applied to a name is not
read as one pattern here.

```voltaic
main : ()
main =
  pairs = [(Some 1, 2), (None, 4)]
  held = [b | Some a in pairs]
  print "{held | ?}"
  ()
```
