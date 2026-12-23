# A bad quote

A `'` must open a character literal or name a lifetime or label. `'ab'` is neither, so the
lexer refuses it with `VLT0013`.

```voltaic
main : ()
main =
  println! \-> "{'ab'}"
```
