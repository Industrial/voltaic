# Polymorphic recursion in a template

A template is copied once per constructor, and its copy is solved again at that
constructor. Inside `depth`'s copy at `Option`, the recursive call is at `m<m<a>>` for an
`m` that nothing fixes: `pure ma` could be any instance. A copy per constructor would
never finish, so `VLT0132` refuses the call rather than choosing one.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a
  bind m f = f m?

depth : Monad m => m a -> u8
depth ma = depth (pure ma)

deepest : Option u8 -> u8
deepest x = depth x

main : ()
main =
  println! \-> "{(deepest (Some 1))}"
  ()
```
