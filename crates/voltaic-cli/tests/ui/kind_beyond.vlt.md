# A kind beyond two arguments

The admitted kinds of a class parameter are `* -> *` and `* -> * -> *`. `Trifunctor`
applies `p` to three arguments, a kind that stays declined, and `VLT0129` refuses it.
`kept` applies a two-argument variable to one, which is the arity error at the kind its
class settled.

```voltaic
class Trifunctor p
  trimap : (a -> b) -> p a a a -> p b b b

class Bifunctor p
  bimap : (a -> b) -> (c -> d) -> p a c -> p b d

kept : Bifunctor p => p a -> p a
kept x = x

main : ()
main =
  println! \-> "unreachable"
  ()
```
