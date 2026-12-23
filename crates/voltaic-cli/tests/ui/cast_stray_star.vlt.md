# A stray `*` after a cast

A `*` after the type of a cast is not part of any type: `VLT0104`.

```voltaic
double : u8 -> u8
double n = n as u8*
```
