# std_push

`out.push $ k + 1` on a `Vec`, with std.imported in the cache (#45, leaf 45f).
`Vec.push` is a method typed by its return type, so the field is marked a
method, and an application of it must still be one call: `out.push(k + 1)`.

```voltaic
pub grow : Vec u8 -> u8 -> Vec u8
grow xs k =
  mut out = xs
  out.push $ k + 1
  out
```
