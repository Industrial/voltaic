# statement_multi_clause

Doc 103 §4.1 at a multi-clause body (#92): each clause's tail `do` is a
tail of the function, since the clauses merge into one `match` that is the
body's last expression. A `statement` instance's `do` there becomes
`let p = e?;` statements in that clause's arm, not a `try` block, in an
ordinary function and in a template's copy alike.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

added : u8 -> Option u8 -> Option u8 -> Option u8
added 0 ma _  = do
  a <- ma
  pure a
added n ma mb = do
  a <- ma
  b <- mb
  pure $ n + a + b

paired : Monad m => u8 -> m u8 -> m u8 -> m u8
paired 0 ma _  = do
  a <- ma
  pure a
paired n ma mb = do
  a <- ma
  b <- mb
  pure $ n + a + b

main : ()
main =
  println! \-> "{(added 0 (Some 1) None) | ?} {(added 1 (Some 2) None) | ?}"
  println! \-> "{(paired 0 (Some 1) None) | ?} {(paired 1 (Some 2) (Some 3)) | ?}"
  ()
```
