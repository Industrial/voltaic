# helper

`fetch` is public and unsigned, and `known` is signed. The caller's behaviour depends on which of them the callee's file has said about.

```voltaic
pub fetch n = n + 1

pub known : u8 -> u8
known n = n
```
