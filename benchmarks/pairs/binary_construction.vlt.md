# Binary construction against a hand-written builder

A binary construction is the stores a hand-written `to_be_bytes` builder makes. The 3-bit
flags and the 13-bit fragment offset share two bytes, written as one big-endian `u16` on
both sides, and `ihl` is masked to its four bits.

```voltaic
header : u8 -> u16 -> u16 -> [u8; 8]
header ihl total fragment = <<4:4, ihl:4, 0:8, total:16, 0x1C46:16, 2:3, fragment:13>>
```
