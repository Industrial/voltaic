# A do in one clause of several

Only the first clause of `first` has a `do` body. The fixture checks that the statement form is emitted inside that clause's match arm and that the second clause is untouched. [doc 103 §4](<../../../../docs/103 - 105 - Specialised Classes.md>) has the form.

```voltaic
first : Option u8 -> bool -> Option u8
first m true  = do
  a <- m
  Some a
first m false = None
```
