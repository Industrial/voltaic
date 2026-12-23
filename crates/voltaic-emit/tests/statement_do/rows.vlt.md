# Every kind of row

One `do` holding a bind, a bare `<- check a` row, an ordinary binding and a trailing expression, under a plain binding and a comment above it. The fixture checks that each kind of row keeps its own shape in the emitted Rust and that the comment survives. [doc 103 §4](<../../../../docs/103 - 105 - Specialised Classes.md>) has the form.

```voltaic
check : u8 -> Option ()
check a = Some ()

sum : Option u8 -> Option u8 -> Option u8
sum ma mb =
  base = 1
  -- every row binds through `?`
  do
    a <- ma
    <- check a
    total = a + base
    b <- mb
    Some $ total + b
```
