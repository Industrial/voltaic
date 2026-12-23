# partial

Depth two fills the arguments it can: `scaled` takes a `u64`, which `base`
is, and an `f64`, which nothing in scope is, so that one stays a hole.

```voltaic
scaled : u64 -> f64 -> u64
scaled n factor = n

total : u64 -> u64
total base = 1 + ?sum
```
