# shadowed_member

A local named like a class member is the local. `pure` below is bound in
`apply`'s body, so `pure x` calls that closure and is not the class's
`pure`: the specialiser leaves it alone rather than refusing it as a member
call it cannot resolve, and the `do` in `both` still lowers.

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

apply : u8 -> Option u8
apply x =
  pure = \v -> Some $ v + 100
  pure x

paired : Option (u8, u8)
paired = both (Some 1) $ Some 2

main : ()
main =
  println! \-> "{(apply 1) | ?} {paired | ?}"
  ()
```
