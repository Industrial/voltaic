# specialised_named_function

#109: a named function passed straight to a template parameter typed
`impl Fn(u8) -> m<u8>` fixes the constructor through its own signature,
as a closure or a value of type `m<_>` already did.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering closure
instance Monad Option
  pure a = Some a

  bind m f = m.and_then f

@voltaic::lowering statement
instance Monad (Result e)
  pure a = Ok a

  bind m f = f m?

left_bound : Monad m => u8 -> (impl Fn(u8) -> m u8) -> m u8
left_bound a f = do
  x <- pure a
  f x

once : Monad m => u8 -> impl FnOnce(u8) -> m u8 -> m u8
once a f = f a

doubled : u8 -> Option u8
doubled n = n.checked_mul 2

checked : u8 -> Result u8 String
checked n = (n.checked_add 100).ok_or ("overflow".to_string ())

left : u8 -> Option u8
left a = left_bound a doubled

right : u8 -> Result u8 String
right a = once a checked

main : ()
main =
  println! \-> "{(left 3) | ?} {(left 200) | ?} {(right 1) | ?} {(right 200) | ?}"
  ()
```
