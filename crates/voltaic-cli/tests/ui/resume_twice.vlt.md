# A frame resumed twice

Doc 125 §9: a suspended frame is resumed exactly once. `Poll` derives `Copy`, so rustc
would let `state` be resumed twice, and the second `resume` would run on a silent copy of
the frame: a multi-shot handler, which stays declined. It is `VLT0189`. Rebinding the
name, as the loop below does, is the way to carry on.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

class Ask
  ask : &Self -> u64 -> u64

@voltaic::lowering resumable derives "Clone Copy Debug"
instance Monad Poll
  pure a = a

  bind m f = f m

poll : u64 -> Poll u64
poll base = do
  first <- ask base
  second <- ask first
  pure $ first + second

main : ()
main =
  mut fine = (poll 1).step ()
  loop
    | fine is Poll::Done _ =
      break
    fine := resume fine 2
  state = (poll 1).step ()
  once  = resume state 2
  twice = resume state 3
  println! \-> "{once | ?} {twice | ?}"
  ()
```
