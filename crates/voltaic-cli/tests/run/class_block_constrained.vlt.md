# class_block_constrained

#523 (doc 141 §4.1): a constrained instance, 3.x's
`instance given <A: Display> Display (Shouted A)`, is a block under `data Shouted a`
headed by the existing `=>` bound clause and the class. The `impl` is generic over the
type's parameter with the bound the clause states.

```voltaic
data Shouted a

  std.fmt.Display a => std.fmt.Display
    fmt : &Self -> &mut std.fmt.Formatter '_ -> std.fmt.Result
    fmt f = write! \-> f \-> "{(it.0.to_string ().to_uppercase ())}!"

main =
  print "{Shouted "hello"} {Shouted 42}"
```
