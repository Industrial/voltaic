# Let-else

`P = e else <diverging>` is Rust's let-else, which is what doc 03 §7.1 chose it for: the
else branch must diverge, and rustc enforces that.

```voltaic
halve : Option i32 -> i32
halve (Some v) = v / 2
halve _        = 0
```
