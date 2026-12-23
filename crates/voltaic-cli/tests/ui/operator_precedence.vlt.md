# A precedence out of range

VLT0124: a declared precedence outside 0 to 9.

Refused rather than clamped, so the number in the source is the number in the table and
`voltaic fmt` prints back what was written.

```voltaic
pick : u32 -> u32 -> u32
pick a b = u32::max a b

infixl 12 <=> = pick
```
