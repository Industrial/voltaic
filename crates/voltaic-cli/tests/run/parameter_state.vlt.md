# parameter_state

Doc 103 §6.3, run. A `parameter, mut` instance writes `State<a, s>` as a
function of `&mut s` returning `a`: every function whose declared return
type is `State<…>` gains the state as its last parameter, a `do` that is
such a function's whole body becomes `let` statements passing the state on,
and a function whose body is a lambda over one name takes that name as its
state parameter. No `State` type is declared or emitted, and nothing is
cloned.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering parameter mut
instance Monad (State s)
  pure a = a

  bind m f = f m

data Counter
  count u32

tick : State u32 Counter
tick = \c ->
  c.count += 1
  c.count

add : u32 -> State () Counter
add n = \c ->
  c.count += n

twice : State (u32, u32) Counter
twice = do
  a <- tick
  add 10
  b <- tick
  pure (a, b)

main : ()
main =
  mut c = Counter {
    count = 0,
  }
  println! \-> "{(twice (&mut c)) | ?}"
  println! \-> "{c.count}"
  ()
```
