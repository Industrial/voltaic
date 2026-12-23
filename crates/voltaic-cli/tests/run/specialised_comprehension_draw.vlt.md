# specialised_comprehension_draw

Doc 103 §10.4, #106: a comprehension draw takes the element type of its
source when the source has a written collection type (`Vec`, `VecDeque`, the
sets, `Option`, or a reference to one), so `x in xs` with `xs : Vec<Option<u8>>`
fixes `both`'s constructor and the call is copied. `.map` over the same `Vec`
is still `VLT0130`: that is `std`'s signature, and #45's to read.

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

paired : Vec (Option u8) -> Vec (Option (u8, u8))
paired xs = [both x x | x in xs] : Vec (Option (u8, u8))

main : ()
main =
  println! \-> "{(paired (vec! \-> Some 1 \-> None)) | ?}"
  ()
```
