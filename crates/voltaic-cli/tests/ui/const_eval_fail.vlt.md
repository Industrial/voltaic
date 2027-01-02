# `?` in a const

`?` carries `fail`, which a const cannot.

```voltaic
FIRST : u32 = (Some 3)?

main : ()
main =
  print "{FIRST}"
  ()
```
