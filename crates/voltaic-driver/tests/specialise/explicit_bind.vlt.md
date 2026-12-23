# explicit_bind

Doc 103 §4.1: under a `statement` instance an explicit `bind m f` is
`f m?`. At a function body's tail, where the declared return is the
constructor, it is written there as `f(m?)`. Anywhere else it is a `try`
block around the same call, as a non-tail `do` is. A lambda `f` is
applied by binding its parameter, `let n = m?;`, as `do { n <- m; … }`
would be, since rustc cannot infer a closure's parameter from a call.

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
  println! \-> "{(twice (Some 3)) | ?} {(stepped None) | ?} {(present (Some 0))} {(larger (Some 5) (Some 2))} {(again (Some 3) lowered) | ?}"
  ()
```
