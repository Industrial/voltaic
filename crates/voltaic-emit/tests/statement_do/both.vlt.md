# Two binds and a tail

The plainest statement-form `do`: two `<-` rows and a final `Some`. It checks that each bind becomes one `let` through `?` and that the last row is the function's tail. [doc 103 §4](<../../../../docs/103 - 105 - Specialised Classes.md>) has the form.

```voltaic
both : Option u8 -> Option u8 -> Option (u8, u8)
both ma mb = do
  a <- ma
  b <- mb
  Some (a, b)
```
