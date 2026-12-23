# plain_do_inferred

Doc 103 §5, run. A plain `do` outside any template has no `m` to read, so
its constructor comes from what the author wrote. `first_doubled`'s `do` is
the body's tail, so the declared return `Option<u8>` names it. `halved`'s is
a binding with an ascription, so the ascription names it. Neither row says
anything Lattice can read: `.first` and `.checked_div` are methods, and
Lattice does not type methods.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

first_doubled : Vec u8 -> Option u8
first_doubled xs = do
  a <- xs.first ().copied ()
  pure $ a * 2

halved : u8 -> u8 -> String
halved n d =
  half : Option u8 = do
    q <- n.checked_div d
    pure $ q / 2
  format! \-> "{half | ?}"

main : ()
main =
  println! \-> "{(first_doubled (vec! \-> 4 \-> 5)) | ?}"
  println! \-> "{(first_doubled (Vec::new ())) | ?}"
  println! \-> "{(halved 12 3)}"
  println! \-> "{(halved 12 0)}"
  ()
```
