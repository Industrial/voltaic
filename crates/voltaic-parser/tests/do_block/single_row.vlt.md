# A do with one row

`lifted` is a `do` holding only `ma`. `do_block.rs` checks that a block with a single row and no bind still parses as a `do`.

```voltaic
lifted : Option u8 -> Option u8
lifted ma = do
  ma
```
