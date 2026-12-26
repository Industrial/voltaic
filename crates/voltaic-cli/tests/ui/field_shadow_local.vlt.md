# A local named like a field

A local binding inside a member may not reuse a field's name, even where the field is never
read, so a bare name means one thing. `VLT0302` names the binder a local (#516). It is typed
because since #511 a plain `step = …` in a member assigns the field, and a typed one binds.

```voltaic
data Counter
  count u32
  step  u32

  doubled : u32
  doubled =
    step : u32 = count * 2
    step

main : ()
main = ()
```
