# A file whose diagnostic quotes a byte range

The refinement mixes a bit operation with integer arithmetic, so the file is refused with
`VLT0801`, and the message names the predicate's bytes. `words` spells `&&` as `and`, one
byte longer, so the migrated file reports the range one byte later: the diagnostics differ
and the file is refused.

```voltaic
even_small : u8 -> u8
even_small (x where x & 1 == 0 && x + 1 < 10) = x

main : ()
main = ()
```
