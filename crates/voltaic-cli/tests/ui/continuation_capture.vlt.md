# A borrow captured by a repeated continuation

Under `#[voltaic::lowering(closure, repeated)]` each row runs inside the closure of the
row before, once per element. `ys` is bound outside that closure, so the closure would
move it out on every call: rustc's `E0507`, or an implicit clone, which Voltaic never
writes. The row is refused instead.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering closure repeated
instance Monad Iterator
  pure a = std::iter::once a
  bind m f = m.flat_map f

grid : impl Iterator<Item = u8> -> impl Iterator<Item = char> -> impl Iterator<Item = (u8, char)>
grid xs ys = do
  a <- xs
  b <- ys
  pure (a, b)

main : ()
main =
  println! \-> "unreachable"
  ()
```
