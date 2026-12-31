# The retired written `?`

A `?` written after a call the compiler already propagates says nothing in 4.0, and is the
retired spelling `VLT0118` ([doc 140 §7.5](<../../../../docs/140 - 141 - What Is Implicit.md#75-diagnostics>)).
In `plain` and in `first` it is only redundant; `first` is
[#759](https://github.com/Industrial/voltaic/issues/759)'s `(f a $ &b)?`, which builds to one
`?` on the whole call. In `quartered` it is worse
([#762](https://github.com/Industrial/voltaic/issues/762)): a `<-` under a statement-lowered
`bind` already writes the `?`, so the one written after `(halved n)` makes `halved(n)??`.
The refusal, a warning until batch 10 made it an error (#513), names `plain`'s. It proves a
`?` supplied by surveying the source again without it, and that survey reads a fresh parse,
where `$` and `<-` are not lowered yet, so `first`'s and `quartered`'s are not refused yet.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

halved : u8 -> Option u8
halved n =
  | n % 2 == 0 = Some $ n / 2
  | _          = None

plain : u8 -> Option u8
plain n =
  h = (halved n)?
  halved h

picked : usize -> &str -> Option char
picked at text = text.chars!.nth at

first : &str -> Option char
first text =
  owned = text.to_string!
  c     = (picked 0 $ &owned)?
  Some c

quartered : u8 -> Option u8
quartered n = do
  h <- (halved n)?
  q <- halved h
  pure q

main : ()
main =
  print "{(quartered 8) | ?} {(quartered 6) | ?}"
  ()
```
