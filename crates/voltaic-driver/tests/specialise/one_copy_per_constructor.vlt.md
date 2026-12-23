# one_copy_per_constructor

Doc 103 §3.3: one copy per template and constructor, however many calls
reach it. Both calls below are at `Option`, so there is one
`__vlt_both_option` and both calls name it.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

-- The template: never emitted, copied once per constructor.
both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

numbers : Option (u8, u16)
numbers = both (Some 1) $ Some 2

letters : Option (char, char)
letters = both (Some 'a') None

main : ()
main =
  println! \-> "{numbers | ?} {letters | ?}"
  ()
```
