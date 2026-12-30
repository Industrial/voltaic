# The retired `with`

A handler is `do h` in Voltaic 4, and a callback bind is the lambda it stands for (#526).
`with` is `VLT0118`, and `voltaic migrate` respells it.

```voltaic
doubled : Option u32 -> Option u32
doubled o =
  with v = o.map
  v * 2
```
