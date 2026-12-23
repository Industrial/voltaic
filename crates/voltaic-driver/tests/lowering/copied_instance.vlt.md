# A copied instance

`Bifunctor` is a `* -> * -> *` class, so its `Result` instance is copied and needs no lowering attribute. `lowering.rs` checks that it is read and defines only the class's members ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
class Bifunctor p
  bimap : (a -> b) -> (c -> d) -> p a c -> p b d

instance Bifunctor Result
  bimap f _g (Ok a)  = Ok $ f a
  bimap _f g (Err e) = Err $ g e
```
