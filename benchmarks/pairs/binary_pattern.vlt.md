# A binary pattern against a hand-written parser

A binary pattern is a slice pattern and the shifts a hand-written parser would make. The
3-bit flags and the 13-bit fragment offset share two bytes, read as one big-endian `u16`
on both sides.

```voltaic
header : &[u8] -> u64
header bytes =
  | bytes is <<4:4, ihl:4, _:8, total:16, _:16, flags:3, fragment:13, ttl:8, ..>> = ihl as u64 + total as u64 + flags as u64 + fragment as u64 + ttl as u64
  | _                                                                             = 0
```
