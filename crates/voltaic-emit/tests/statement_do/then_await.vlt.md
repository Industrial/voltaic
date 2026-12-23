# A do beside a postfix bind

`both` is a statement-form `do`; `later` binds with `x <- ready ()` outside any `do`, which is an `.await`. The fixture checks that the two meanings of `<-` stay apart in one file: `?` in the first, `.await` in the second. [doc 103 §4](<../../../../docs/103 - 105 - Specialised Classes.md>) has the form.

```voltaic
both : Option u8 -> Option u8 -> Option (u8, u8)
both ma mb = do
  a <- ma
  b <- mb
  Some (a, b)

later : ()
later =
  x <- ready ()
  ()
```
