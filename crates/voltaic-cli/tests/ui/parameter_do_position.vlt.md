# A `do` at a `parameter` instance outside a function

A `do` at a `parameter` instance needs the state for its rows, and the state is a
parameter only of a function whose declared return type is the instance's. A `do` bound to
a local inside such a function is not its body, so nothing passes the state to it.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering parameter mut
instance Monad (State s)
  pure a = a
  bind m f = f m

tick : State u32 u32
tick = \c ->
  *c += 1
  *c

inner : State u32 u32
inner =
  n = do
    a <- tick
    pure a
  n

main : ()
main =
  mut c = 0
  println! \-> "{(inner (&mut c))}"
  ()
```
