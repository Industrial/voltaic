# assign_same_depth

#511, run (doc 140 §5.1). A plain `=` over a name bound **at the same depth** binds a new
name, a Rust shadow, so its type may change: `count` is a `&str`, then the `usize` its
length is. A function's parameters are at the depth of its body's top level, so
`text = text.trim!` rebinds the parameter rather than assigning to it. The rebinding is
meant, so the 3.x lint that warns on it (`VLT1003`, retired at refusal) is allowed.

```voltaic
tidy : &str -> String
tidy text =
  text = text.trim!
  text.to_uppercase!

main =
  count = "three"
  @voltaic::allow shadow
  count = count.len!
  print "{count} {tidy "  hi  "}"
```
