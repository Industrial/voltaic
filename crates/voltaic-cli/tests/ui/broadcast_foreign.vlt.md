# A broadcast over a `String`

A broadcast runs over slices, `Vec`s, arrays and numbers. A `String` is none of them.

```voltaic
repeated : String -> &[u32] -> Vec u32
repeated s counts = (s .* counts).collect ()
```
