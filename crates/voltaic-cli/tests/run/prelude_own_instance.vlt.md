# prelude_own_instance

Industrial/voltaic#850, run. This file keeps the prelude's `Monad` class
and writes its own instance for `Option`, in the `closure` form, so a `do`
over `Option` becomes `.and_then` closures. The prelude then adds only
its `Result` instance: a file's own instance replaces the prelude's for
that constructor rather than being refused as a second one.

```voltaic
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

named : Result u8 String -> Result char String -> Result (u8, char) String
named x y = both x y

main : ()
main =
  println! \-> "{(paired (Some 1) (Some 'x')) | ?}"
  println! \-> "{(paired None (Some 'x')) | ?}"
  println! \-> "{(named (Ok 1) (Ok 'x')) | ?}"
  ()
```
