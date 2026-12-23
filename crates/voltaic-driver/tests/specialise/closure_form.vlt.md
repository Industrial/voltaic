# closure_form

Doc 103 §4.2: a `closure` instance names its bind method, and a copy's
`do` becomes the `do .and_then` block, so its Rust is the same
`.and_then(move |a| …)` chain `tests/golden/bind.vrs` holds.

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

paired : Parser (u8, char)
paired = both (Parser {
  value = Some 1,
}) (Parser {
  value = Some 'x',
})

main : ()
main =
  println! \-> "{paired.value | ?}"
  ()
```
