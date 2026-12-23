# A template passed as a value

A template is copied once per constructor it is called at, so it has no single Rust
function to pass around. Passing `both` as a value would need a `forall` Voltaic does not
have, and `VLT0130` refuses it where it is named. `both (Some 1) (Some 2)` builds.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a
  bind m f = f m?

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

applied : impl Fn(Option u8, Option u8) -> Option (u8, u8) -> Option (u8, u8)
applied f = f (Some 1) (Some 2)

paired : Option (u8, u8)
paired = applied both

main : ()
main =
  println! \-> "{paired | ?}"
  ()
```
