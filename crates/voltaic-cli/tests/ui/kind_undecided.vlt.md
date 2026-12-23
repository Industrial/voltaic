# A constructor variable of two kinds

A constructor variable's kind is read from its uses, with no annotation. `Shape`'s members
apply `p` to one argument in `single` and to two in `double`, so nothing settles which
kind it has, and `VLT0129` asks for uses that agree rather than choosing one. `both` is
the same case at a template: `m` is bounded by a class of each kind.

```voltaic
class Shape p
  single : a -> p a
  double : a -> c -> p a c

class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

class Bifunctor p
  bimap : (a -> b) -> (c -> d) -> p a c -> p b d

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

both : Monad m, Bifunctor m => m a -> m a
both x = x

main : ()
main =
  println! \-> "unreachable"
  ()
```
