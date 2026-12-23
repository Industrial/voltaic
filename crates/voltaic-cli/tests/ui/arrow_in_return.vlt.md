# An arrow in a result type

An arrow type in a result position has no Rust spelling; only a parameter takes one.
`VLT0136`.

```voltaic
adder : u8 -> (u8 -> u8)
adder a = \b -> a + b
```
