# A pattern test that binds, used as a value

A pattern test used as a value is a `bool`, so it has nowhere to put a name. Each of these
binds one outside a ladder condition; the ladder row at the end binds `v` and is accepted.

```voltaic
main : ()
main =
  head  = Some 3
  bound = head is Some n && true
  under = !(head is Some m)
  as_is = head is whole @ Some _
  empty = head is None
  kept =
    | head is Some v = v
    | _              = 0
  println! \-> "{bound} {under} {as_is} {empty} {kept}"
  ()
```
