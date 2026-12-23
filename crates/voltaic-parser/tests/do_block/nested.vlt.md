# A do inside a do

`found` is bound to a `do` whose second bind is itself a `do`. `do_block.rs` checks that the parser builds both blocks and leaves choosing their form to the driver.

```voltaic
paired : Option u8 -> Option u8 -> Option (u8, u8)
paired ma mb =
  found = do
    a <- ma
    b <- do
      c <- mb
      Some c
    Some (a, b)
  found
```
