# specialised_closure

Doc 103 §4.2, run. A `closure` instance names the method its `bind` calls,
and every `do` it resolves becomes that method's nested closures: the copy
of `both` below is the same `.and_then(move |a| …)` chain `do .and_then`
writes in `tests/golden/bind.vrs`. `run.rs` asserts the two texts agree.

The instance is over `Option`; the same instance over a user `data Parser` is
`crates/voltaic-driver/tests/specialise/closure_form.vlt` and the bench pair
`benchmarks/pairs/specialised_closure.vlt`.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering closure
instance Monad Option
  pure a = Some a

  bind m f = m.and_then f

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

paired : Option u8 -> Option char -> Option (u8, char)
paired x y = both x y

main : ()
main =
  println! \-> "{(paired (Some 1) (Some 'x')) | ?}"
  println! \-> "{(paired (Some 1) None) | ?}"
  ()
```
