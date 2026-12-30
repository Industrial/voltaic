# The retired backslash lambda

Voltaic 4 writes a lambda without the backslash, `x -> x * 2` (#507). `VLT0118`, and
`voltaic migrate` respells it.

```voltaic
doubled : Vec i32 -> Vec i32
doubled xs = (xs.into_iter!.map (\x -> x * 2)).collect!
```
