# A `newtype` with two fields

A `newtype` holds one constructor with one field, so a second field is `VLT0111`. The
caret is on the second field, the first one a `newtype` cannot hold. `data Span = Span
usize usize` is what was meant.

```voltaic
newtype Span = Span usize usize
```
