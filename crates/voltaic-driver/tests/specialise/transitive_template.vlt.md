# transitive_template

Doc 103 §3.1 step 3: a copy is solved again, so a template it calls is
copied at the same constructor. Only `triple` is called from ordinary code;
`__vlt_both_option` exists because `__vlt_triple_option` calls it.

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

triple : Monad m => m a -> m b -> m c -> m (a, b, c)
triple ma mb mc = do
  (a, b) <- ~both ma mb
  c <- mc
  pure (a, b, c)

gathered : Option (u8, u8, u8)
gathered = triple (Some 1) (Some 2) $ Some 3

main : ()
main =
  println! \-> "{gathered | ?}"
  ()
```
