# The retired `:=`

Voltaic 4 writes an assignment as `x = v` (#511). `:=` is `VLT0118`, and
`voltaic migrate` respells it.

```voltaic
total : u32 -> u32
total n =
  sum = 0
  | n > 0 =
    sum := n
  sum
```
