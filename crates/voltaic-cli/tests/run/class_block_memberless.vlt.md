# class_block_memberless

#523 (doc 141 §4.1): a class whose members all have defaults, or none at all, is written
under its type as its header alone, with nothing indented below it. `Error` under
`data Failure` is the empty `impl` the 3.x `instance Error Failure` emitted, so a
`Failure` goes into a `Box (dyn Error)`. The header may be the last line of the `data`.

```voltaic
import std.error.Error

@derive Debug
data Failure
  reason String

  std.fmt.Display
    fmt : &Self -> &mut std.fmt.Formatter '_ -> std.fmt.Result
    fmt f = write f "failed: {reason}"

  Error

main =
  boxed : Box (dyn Error) = Box.new $ Failure reason: (String.from "disk full")
  print "{boxed}"
```
