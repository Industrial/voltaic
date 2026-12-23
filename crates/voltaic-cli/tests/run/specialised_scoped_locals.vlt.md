# specialised_scoped_locals

A local named like a class member is the local only where it is in scope.
In `before`, the `pure x` on the first line is written before the local
`pure` is bound, so it is the class's `pure` and is inlined; the `pure`
after the binding is the closure. In `outside`, `bind` and `pure` are
parameters of the lambda `twice`, and the calls outside that lambda are
the class's: `bind` becomes `.and_then` and `pure` is inlined. In `armed`,
the first arm binds `pure` and the second arm's `pure 0` is the class's.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering closure
instance Monad Option
  pure a = Some a

  bind m f = m.and_then f

before : u8 -> Option u8
before x =
  lifted : Option u8 = pure x
  pure = \v -> v + 1
  lifted.map pure

outside : Option u8 -> Option (u8, u8)
outside m =
  twice = \pure bind -> (pure, bind)
  doubled : Option (u8, u8) = bind m (\v -> Some $ twice v v)
  fallback : Option (u8, u8) = pure (0, 0)
  doubled.or fallback

armed : Option u8 -> Option u8
armed m =
  | m is Some pure = Some $ pure + 1
  | m is None      = pure 0

main : ()
main =
  println! \-> "{(before 1) | ?} {(outside (Some 2)) | ?} {(outside None) | ?}"
  println! \-> "{(armed (Some 4)) | ?} {(armed None) | ?}"
  ()
```
