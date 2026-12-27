# One program, two spellings

One of a pair: `words_3x` and `words_40` spell the same program in 3.x and in 4.0, and
must parse to the same tree ([doc 139 §3.2 and §4.2](<../../../../docs/139 - Voltaic 4 Tokens.md>)).

```voltaic
ready : bool -> bool -> bool -> bool
ready loaded stale forced = loaded and not stale or forced

bits : u8 -> u8 -> u8
bits mask flags = (not mask) & flags

bucket : Option u8 -> u8
bucket o =
  | o is Some n and n > 5           = 1
  | o is Some 0 and (true or false) = 2
  | _                               = 0

tight : Option u8 -> bool
tight head = head is None or Some 0
```
