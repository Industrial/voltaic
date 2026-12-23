# callee

Doc 125 §5: `base.vlt` with the body of a function the block calls changed.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering resumable derives "Clone Debug"
instance Monad Checkout
  pure a = a

  bind m f = f m

price : u64 -> u64
price n = n * 4

spare : u64 -> u64
spare n = n + 1

checkout : u64 -> Checkout u64
checkout count = do
  base <- price count
  total <- base + 1
  pure $ total + base
```
