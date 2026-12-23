# `?` in a const

`?` carries `fail`, which a const cannot.

```voltaic
const FIRST : u32 = (Some 3)?

main : ()
main =
  println! \-> "{FIRST}"
  ()
```
