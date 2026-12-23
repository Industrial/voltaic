# Site case arm

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: site case arm. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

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

chosen : bool -> Option u8 -> Option char -> Option (u8, char)
chosen flag x y =
  | flag is true  = both x y
  | flag is false = None

picked : bool -> Vec u8 -> Option u8
picked flag xs =
  | flag is true  =
    do
      a <- xs.first ().copied ()
      Some a
  | flag is false = None
```
