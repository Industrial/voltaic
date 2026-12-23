# The callback bind

The callback bind. `with v = o.map` rewrites every statement after it into the closure
`o.map` is handed, so a callback reads like a `let`. The generated closure carries a
block, `|v| { v * 2 }`, where a Rust author writes the expression bare; that block is the
whole difference, and this pair shows it costs nothing. [Doc 30
§3.3](<../../docs/30 - Bind.md>) is the design.

```voltaic
scale : Option i32 -> Option i32
scale o =
  with v = o.map
  v * 2
```
