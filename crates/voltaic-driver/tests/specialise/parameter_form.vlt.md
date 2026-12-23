# parameter_form

Doc 103 §6.3: a `parameter, mut` instance never reaches the Rust as a type.
Each function whose declared return type is `State<…>` takes the state as
its last parameter and returns the element; a `do` that is such a
function's whole body becomes `let` rows passing the state on; and a body
that is a lambda over one name takes that name as the state parameter.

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
