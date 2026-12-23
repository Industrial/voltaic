# A borrow across a `static` continuation

Under `#[voltaic::lowering(closure, static)]` every row after the first runs inside a
continuation that must be `'static`. `key` is a `&str` parameter, so using it in `pure`
would capture a borrow in that closure: rustc's `E0521`, against generated code. It is
refused at the use.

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

keyed : &str -> Effect usize String
keyed key = do
  a <- load
  pure $ key.len () + 1

main : ()
main =
  println! \-> "unreachable"
  ()
```
