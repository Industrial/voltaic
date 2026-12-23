# The retired composition operators

The composition operators `>>>` and `<<<` are deleted: `VLT0118`. A composition is a
lambda that applies both functions. [Doc 87
§5.3](<../../../../docs/87 - Voltaic 2 Surface Design.md>) is the design.

```voltaic
wrap : &str -> String
wrap s = "[{s}]"

widths : Vec (Vec (Vec i32)) -> usize
widths rows = rows.len ()

shouted : &str -> String
shouted s =
  loud = wrap >>> .to_uppercase
  loud s
```
