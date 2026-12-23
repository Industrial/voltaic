# Polymorphic recursion over two arguments

`VLT0132`'s bound covers a two-argument constructor variable unchanged. Inside `depth`'s
copy at `Result`, the recursive call is at `p<p<a, c>, p<a, c>>` for a `p` nothing fixes,
since `paired` could be any instance's. A copy per constructor would never finish, so the
call is refused rather than one being chosen.

```voltaic
class Bifunctor p
  bimap : (a -> b) -> (c -> d) -> p a c -> p b d
  paired : a -> c -> p a c

instance Bifunctor Result
  bimap f _g (Ok a)  = Ok $ f a
  bimap _f g (Err e) = Err $ g e

  paired a _c = Ok a

depth : Bifunctor p => p a c -> u8
depth x = depth $ paired x x

deepest : Result u8 u8 -> u8
deepest r = depth r

main : ()
main =
  println! \-> "{(deepest (Ok 1))}"
  ()
```
