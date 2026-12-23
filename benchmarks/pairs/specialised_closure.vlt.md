# A template at a closure instance

1's third bench pair: a `closure` instance over a user type. The copy `__vlt_both_parser`
writes its `do` as the `.and_then(move |a| …)` chain §4.2 names, and the `.rs` half is
that helper written by hand. `benchmarks/flat/specialised_closure.rs` writes the chain
inline in `pair_parsers`, and the two compile to the same machine code.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

data Parser
  value (Option a)

  and_then : Self -> impl FnOnce(a) -> Parser b -> Parser b
  and_then f =
    | it.value is Some v = f v
    | it.value is None   = Parser {
      value = None,
    }

@voltaic::lowering closure
instance Monad Parser
  pure a = Parser {
    value = Some a,
  }

  bind m f = m.and_then f

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

pair_parsers : Parser u32 -> Parser u32 -> Parser (u32, u32)
pair_parsers x y = both x y
```
