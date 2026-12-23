# statement_multi_clause

Doc 103 §4.1 at a multi-clause body (#92), run under both lowerings. Each
clause's tail `do` is written as `?` statements in its `match` arm for the
`statement` instance and as `.and_then` for the `closure` one, and the
lines agree: a `None` or an `Err` in a row ends that clause.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad (Result e)
  pure a = Ok a

  bind m f = f m?

@voltaic::lowering closure
instance Monad Option
  pure a = Some a

  bind m f = m.and_then f

paired : Monad m => u8 -> m u8 -> m u8 -> m u8
paired 0 ma _  = do
  a <- ma
  pure a
paired n ma mb = do
  a <- ma
  b <- mb
  pure $ n + a + b

counted : u8 -> Result u8 String -> Result u8 String
counted 0 ma = do
  a <- ma
  pure a
counted n ma = do
  a <- ma
  pure $ n + a

failed : Result u8 String
failed = Err $ String::from "failed"

three : Result u8 String
three = Ok 3

main : ()
main =
  println! \-> "{(paired 0 (Ok 1) failed) | ?} {(paired 1 (Ok 2) three) | ?} {(paired 1 (Ok 2) failed) | ?}"
  println! \-> "{(paired 0 (Some 1) None) | ?} {(paired 1 (Some 2) (Some 3)) | ?} {(paired 1 (Some 2) None) | ?}"
  println! \-> "{(counted 0 (Ok 4)) | ?} {(counted 1 (Ok 4)) | ?} {(counted 1 failed) | ?}"
  ()
```
