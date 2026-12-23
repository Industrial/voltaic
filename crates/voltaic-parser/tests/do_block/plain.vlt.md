# A plain do

Two binds and a final `Some` in one `do` at the tail of `both`. `do_block.rs` checks that the parser leaves the block's form unresolved, since choosing the statement or the closure form is the driver's `specialise` pass ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
both : Option u8 -> Option u8 -> Option (u8, u8)
both ma mb = do
  a <- ma
  b <- mb
  Some (a, b)
```
