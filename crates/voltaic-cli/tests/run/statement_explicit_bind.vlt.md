# statement_explicit_bind

Doc 103 §4.1, run (#80). An explicit `bind m f` under a `statement`
instance is `f m?`: at a tail it returns early on the first `None`, and
elsewhere it is a `try` block that does. The lines show a `Some` passed
through, a `None` stopping each form, and a template copy at `Option`.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

lowered : u8 -> Option u8
lowered n = n.checked_sub 1

twice : Option u8 -> Option u8
twice m = bind m lowered

stepped : Option u8 -> Option u8
stepped m = bind m (\n -> n.checked_add 1)

present : Option u8 -> bool
present m =
  found = bind m lowered
  found.is_some ()

larger : Option u8 -> Option u8 -> bool
larger m limit =
  kept = bind m (\n -> limit.filter (\l -> n > *l))
  kept.is_some ()

again : Monad m => m a -> impl FnOnce(a) -> m b -> m b
again m f = bind m f

main : ()
main =
  println! \-> "{(twice (Some 3)) | ?} {(twice (Some 0)) | ?} {(twice None) | ?}"
  println! \-> "{(stepped (Some 1)) | ?} {(stepped (Some 255)) | ?} {(stepped None) | ?}"
  println! \-> "{(present (Some 2))} {(present (Some 0))} {(present None)}"
  println! \-> "{(larger (Some 5) (Some 2))} {(larger (Some 1) (Some 2))} {(larger None (Some 2))}"
  println! \-> "{(again (Some 3) lowered) | ?} {(again None lowered) | ?}"
  ()
```
