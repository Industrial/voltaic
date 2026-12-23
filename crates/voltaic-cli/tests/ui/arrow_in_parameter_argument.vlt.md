# An arrow in a parameter's type argument

A parameter whose type is a function taking a function nests one arrow inside another,
which Rust cannot spell: `VLT0136`.

```voltaic
twice : ((u8 -> u8) -> u8) -> u8
twice f = 1
```
