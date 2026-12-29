# A `return` inside a binding's value

The ladder is the value of `half`, not the function's result, so dropping the `return`
would bind it instead of returning it.

```voltaic
halved : u32 -> u32
halved n =
  half =
    | n == 0 = return 0
    | _      = n / 2
  half + 1
```
