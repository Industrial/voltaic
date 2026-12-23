# A template at a `static` instance

A template is not copied at a `static` instance in milestone 2. Its copy would keep `A`
and `B` generic, and `flat_map` needs `Send + 'static` on them, which nothing in the
template or the instance writes; rustc would reject the copy at a function the author
never wrote.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

data Effect
  value Result a e


flat_map : given <B, F: FnOnce(A) -> Effect<B, E> + Send + 'static> Self -> F -> Effect B E
flat_map (it Effect a e) f =
  | it.value is Ok v =
    f v
  | it.value is Err x =
    Effect {
      value = Err x,
    }

@voltaic::lowering closure static
instance Monad (Effect e)
  pure a = Effect {
    value = Ok a,
  }
  bind m f = m.flat_map f

load : Effect u32 String
load = Effect {
  value = Ok 40,
}

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

paired : Effect (u32, u32) String
paired = both load load

main : ()
main =
  println! \-> "unreachable"
  ()
```
