# A local named like a field

A local binding inside a member may not reuse a field's name either, even where the
field is never read: the rule is on the binder, so a bare name in a member always means
exactly one thing. `VLT0302` names the binder a local (#516).

```voltaic
data Counter
  count u32
  step  u32

  doubled : u32
  doubled =
    step = count * 2
    step

main : ()
main = ()
```
