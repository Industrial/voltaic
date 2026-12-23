# genuine_conflict

`wrap n` is `Option<u8>`, and the ascription says `Option<bool>`.

```voltaic
wrap : a -> Option a
wrap x = Some x

wrong : u8 -> Option bool
wrong n = wrap n
```
