# A borrow live across a suspension

Doc 125 §9: a suspension is a bind, so what is live across it is stored in the suspended
frame, and a frame cannot store a borrow. `label` borrows `text` and is named after the
suspension, and the request of `hint` is itself a `&str`: each is `VLT0134`, and Voltaic
clones neither.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

class Ask
  ask : &Self -> String -> u64

class Hint
  hint : &Self -> &str -> u64

@voltaic::lowering resumable
instance Monad Held
  pure a = a

  bind m f = f m

@voltaic::lowering resumable
instance Monad Lent
  pure a = a

  bind m f = f m

held : String -> Held usize
held text = do
  label : &str = text.as_str ()
  years <- ask $ "age".to_string ()
  pure $ label.len () + years as usize

lent : u64 -> Lent u64
lent base = do
  years <- hint "age"
  pure $ base + years

main : ()
main =
  _ = held $ "ada".to_string ()
  _ = lent 1
  ()
```
