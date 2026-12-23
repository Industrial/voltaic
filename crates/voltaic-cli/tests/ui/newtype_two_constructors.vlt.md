# A `newtype` with two constructors

A `newtype` with two constructors is `VLT0111`: the keyword means one constructor with one
field, so it never makes an enum. `data Shade = Light | Dark` is the declaration that was
meant.

```voltaic
newtype Shade = Light | Dark
```
