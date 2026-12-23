# applied

`applied` calls `scaled` with its own argument and a literal. `voltaic explain` follows the call to show where each type was learned.

```voltaic
scaled : u64 -> u64 -> u64
scaled factor n = factor * n

applied : u64 -> u64
applied n = scaled n 4
```
