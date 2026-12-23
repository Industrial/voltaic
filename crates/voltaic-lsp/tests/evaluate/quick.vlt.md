# A binding that answers at once

`total` sums a range. `evaluate.rs` uses it as the batch that finishes inside the wall clock, beside [`slow`](slow.vlt.md).

```voltaic
total : i32
total = (1..=10).sum ()
```
