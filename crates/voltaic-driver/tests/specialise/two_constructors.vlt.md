# two_constructors

Doc 103 §10.4, #91: a template with two constructor variables is copied
once per pair of constructors, named for both in the order its bounds name
them. `paired` at `Option` and `Result` is `__vlt_paired_option_result`; the
`do`s and `both` calls inside it resolve each at its own constructor.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

@voltaic::lowering statement
instance Monad (Result e)
  pure a = Ok a

  bind m f = f m?

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

paired : Monad m, Monad n => m a -> m b -> n c -> n d -> (m (a, b), n (c, d))
paired ma mb nc nd = (both ma mb, both nc nd)

lifted : Monad m, Monad n => m a -> n b -> (m a, n b)
lifted ma nb =
  left = do
    a <- ma
    pure a
  right = do
    b <- nb
    pure b
  (left, right)

mixed : (Option (u8, char), Result (i32, bool) String)
mixed = paired (Some 1) (Some 'x') (Ok 2) $ Ok true

flipped : (Result (u8, u8) String, Option (char, char))
flipped = paired (Ok 3) (Err $ String::from "no") (Some 'a') None

same : (Option u8, Option char)
same = lifted (Some 4) $ Some 'y'

main : ()
main =
  println! \-> "{mixed | ?}"
  println! \-> "{flipped | ?}"
  println! \-> "{same | ?}"
  ()
```
