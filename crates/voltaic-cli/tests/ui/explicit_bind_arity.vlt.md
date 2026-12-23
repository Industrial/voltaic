# A `bind` with one argument

An explicit `bind m f` under a `statement` instance is `f m?`, which needs both arguments.
A `bind` applied to one is a function still waiting for its `f`, and `?` has no `m` to
apply to until it gets one, so it is refused rather than wrapped in a closure.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a
  bind m f = f m?

lowered : u8 -> Option u8
lowered n = .checked_sub 1 n

later : Option u8 -> Option u8
later m =
  step = bind m
  step lowered

main : ()
main =
  println! \-> "{(later (Some 3)) | ?}"
  ()
```
