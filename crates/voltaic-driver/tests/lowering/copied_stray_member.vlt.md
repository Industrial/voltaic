# A copied instance with a member of its own

The `Bifunctor` instance defines `second`, which the class does not have. `lowering.rs` checks it is refused.

```voltaic
class Bifunctor p
  bimap : (a -> b) -> (c -> d) -> p a c -> p b d

instance Bifunctor Result
  bimap f _g (Ok a)  = Ok $ f a
  bimap _f g (Err e) = Err $ g e

  second g r = bimap (\a -> a) g r
```
