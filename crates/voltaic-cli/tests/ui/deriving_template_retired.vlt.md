# The retired `deriving template`

`deriving template` is deleted: `VLT0118`.

```voltaic
deriving template Forward
  instance Display Target
    fmt : &Self -> &mut Formatter<'_> -> Result
    fmt it f = Display::fmt (&it.Field0) f
```
