# A template at `Option`

1's second bench pair: `specialised_try`'s template, specialised at `Option` instead of
`Result`. The copy is `__vlt_both_option`, its `do` written `let a = ma?; let b = mb?;`
because the instance is `statement` form, and the `.rs` half is that helper written by
hand.

It has no flat twin under `benchmarks/flat/`: against `?` written flat in `pair_options`,
its x86-64 code differs in one commutative operand order, which `zero_cost.rs` records
rather than normalises away.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

pair_options : Option u32 -> Option u32 -> Option (u32, u32)
pair_options x y = both x y
```
