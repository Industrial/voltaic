# A bare row in a statement-form do

A `do` whose first row has no `<-` still runs it through `?` and discards the value. The fixture checks that `g` and `check a` come out as `g?;` and `check(a)?;`, with an ordinary binding between them. [doc 103 §4](<../../../../docs/103 - 105 - Specialised Classes.md>) has the statement form.

```voltaic
check : u8 -> Option ()
check a = Some ()

gate : Option () -> Option u8 -> Option u8
gate g ma = do
  -- a row with no `<-` still binds, and discards its value
  g
  a <- ma
  check a
  total = a + 1
  Some total
```
