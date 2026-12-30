# Instances for type constructors this file does not declare

`Option` and `Result e` are foreign type constructors, so each instance's home is the top
level, `instance` with the word deleted
([#530](<../../../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>)).
The rewrite deletes the word on `Monad Option`, and passes over `Monad (Result e)`, which is
such a block already: before #789 and #793 it refused both, the second even after the
word was deleted by hand.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

@voltaic::lowering closure
Monad (Result e)
  pure a = Ok a

  bind m f = m.and_then f

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

paired : Option u8 -> Option char -> Option (u8, char)
paired x y = both x y

checked : Result u8 String -> Result u8 String -> Result (u8, u8) String
checked x y = both x y
```
