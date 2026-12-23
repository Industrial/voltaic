# A `parameter` value outside a parameter

Under `parameter` lowering a `State<…>` value is a function of the state, so it exists
only as a call that is given the state: a row of a `do` that is a stateful function's
whole body, that function's tail, or a call with the state as its last argument. Binding
`tick` to a name here would store a value Rust has no type for.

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

stored : u32 -> u32
stored x =
  t = tick
  x

main : ()
main =
  println! \-> "{(stored 1)}"
  ()
```
