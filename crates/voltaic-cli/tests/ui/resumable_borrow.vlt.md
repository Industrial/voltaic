# A borrow stored across a resumable bind

Every value live across a bind of a resumable `do` is a field of its state enum, and a
stored state cannot hold a borrow. `name` is a `&str` parameter used after the bind, so it
is refused: `VLT0134`, the same code that refuses a borrow in a `'static` continuation. No
clone is inserted.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering resumable
instance Monad Step
  pure a = a

  bind m f = f m

double : u64 -> u64
double n = n * 2

greet : &str -> Step usize
greet name = do
  n <- double 2
  pure (name.len () + n as usize)
```
