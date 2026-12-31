# retired_must

#509, `VLT0118`. `.must` unwraps, which is a call with no arguments, so Voltaic 4 writes it
`.must!` like every other one (Q7 of
[doc 138 §6.2](<../../../../docs/138 - Voltaic 4 Plan of Plans.md#62-surface-batch-0-a>)).
The bare `.must` is refused, and the spelled one on the line below is not.

```voltaic
port : &str -> Result u16 String
port text = text.parse!.map_err (e -> e.to_string!)

main =
  a = (port "80").must
  b = (port "81").must!
  print "{a} {b}"
```
