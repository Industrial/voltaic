# effect_form

Doc 103 §6.5: a `static` closure instance over a stand-in `Effect` lowers a
`do` at a concrete `Effect` to the `.flat_map(move |a| …)` chain.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

data Effect
  value (Result a e)

flat_map : given <B, F: FnOnce(A) -> Effect<B, E> + Send + 'static> Self -> F -> Effect B E
flat_map (it Effect a e) f =
  | it.value is Ok v  = f v
  | it.value is Err x = Effect {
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

fetch : u32 -> Effect u32 String
fetch n = Effect {
  value = Ok $ n + 2,
}

total : Effect u32 String
total = do
  a <- load
  b <- fetch a
  pure $ a + b

sized : &str -> Effect usize String
sized key = Effect {
  value = Ok $ key.len (),
}

measured : &str -> Effect usize String
measured key = do
  n <- sized key
  pure $ n * 2

main : ()
main =
  println! \-> "{total.value | ?}"
  println! \-> "{(measured "abc").value | ?}"
  ()
```
