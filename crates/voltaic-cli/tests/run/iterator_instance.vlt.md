# iterator_instance

Doc 103 §6.4, run. `Iterator` is a trait, not a type constructor, so an
instance over it is a special case: a copy's `m<x>` is written
`impl Iterator<Item = X>`, and a `do` becomes the `.flat_map(move |a| …)`
chain its `bind` names. `repeated` says the continuation runs once per
element; each row here builds its iterator from the row before, so nothing
is moved out of a closure twice and nothing is cloned.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering closure repeated
instance Monad Iterator
  pure a = std::iter::once a

  bind m f = m.flat_map f

pairs : u32 -> impl Iterator<Item = (u32, u32)>
pairs n = do
  a <- 1..n
  b <- 0..a
  pure (a, b)

flatten : Monad m => m (m a) -> m a
flatten mma = do
  ma <- mma
  ma

flat : Vec (Vec u8) -> impl Iterator<Item = u8>
flat xs = flatten $ xs.into_iter ().map (\v -> v.into_iter ())

main : ()
main =
  println! \-> "{(.collect (pairs 4) : Vec (u32, u32)) | ?}"
  mut rows : Vec (Vec u8) = Vec::new ()
  rows.push (vec! \-> 1 \-> 2)
  rows.push (Vec::new ())
  rows.push (vec! \-> 3)
  println! \-> "{(.collect (flat rows) : Vec u8) | ?}"
  ()
```
