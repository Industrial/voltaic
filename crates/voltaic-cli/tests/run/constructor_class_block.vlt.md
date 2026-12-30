# constructor_class_block

#779, run. An instance of a `* -> *` class for a type the file declares is a top-level class
block, `Monad Parser`: the type fills the class's constructor parameter, which a block under
`data Parser` could not say.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

data Parser
  value (Option a)

  and_then : Self -> impl FnOnce (a -> Parser b) -> Parser b
  and_then f =
    | it.value is Some v = f v
    | it.value is None   = Parser value: None

@voltaic::lowering closure
Monad Parser
  pure a = Parser value: (Some a)

  bind m f = m.and_then f

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

main =
  x : Parser u32 = Parser value: (Some 1)
  y : Parser u32 = Parser value: (Some 2)
  z = both x y
  print "{z.value:?}"
```
