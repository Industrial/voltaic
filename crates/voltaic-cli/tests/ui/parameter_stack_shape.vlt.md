# A stacked `parameter` instance of the wrong shape

A `parameter` instance that names a base stacks over it in statement form, so its `bind`
must be `bind m f = f m?`. A closure-shaped `bind` would ask for a parameter layer over a
closure-form base, which is not one of the admitted stacks.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering parameter mut Option
instance Monad (Search s)
  pure a = Some a
  bind m f = m.and_then f

main : ()
main =
  println! \-> "unreachable"
  ()
```
