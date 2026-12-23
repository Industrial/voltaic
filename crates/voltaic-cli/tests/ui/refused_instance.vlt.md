# An instance with an unknown member

`instance Chain Option` has a member that is not `bind` or `pure`, and `VLT0131` refuses
it. That is the only error: `pair` is called at `Option`, and `Option` does have an
instance of `Chain` — a refused one — so a second `VLT0130` claiming the instance does not
exist would be false.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

class Chain m
  wrap : a -> m a
  link : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a
  bind m f = f m?

@voltaic::lowering closure
instance Chain Option
  wrap a = Some a
  link m f = .and_then f m

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

pair : Chain m => m a -> m b -> m (a, b)
pair ma mb = do
  a <- ma
  b <- mb
  wrap (a, b)

x : Option (u8, u8)
x = both (Some 1) (Some 2)

y : Option (u8, u8)
y = pair (Some 3) (Some 4)

main : ()
main =
  println! \-> "{x | ?} {y | ?}"
  ()
```
