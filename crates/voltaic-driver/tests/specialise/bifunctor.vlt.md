# bifunctor

Doc 115 §3: `p` is applied to two arguments, so `Bifunctor` is a class
over `* -> * -> *` constructors. Its instances are copied rather than read:
`bimap` is copied once per constructor it is called at, after the instance
it came from, and the template `swapped` is copied as any template is.
`Keyed k`'s remaining argument stays a generic of each copy.

```voltaic
data Keyed
  = Found a
  | Missing b
  | Pending k

class Bifunctor p
  bimap : (a -> b) -> (c -> d) -> p a c -> p b d

instance Bifunctor Result
  bimap f _g (Ok a)  = Ok $ f a
  bimap _f g (Err e) = Err $ g e

instance Bifunctor (Keyed k)
  bimap f _g (Found a)    = Found $ f a
  bimap _f g (Missing c)  = Missing $ g c
  bimap _f _g (Pending k) = Pending k

swapped : Bifunctor p => p u8 char -> p char u8
swapped x = bimap (\n -> char::from n) (\c -> c as u8) x

checked : Result u8 char -> Result char u8
checked r = swapped r

keyed : Keyed u8 char u32 -> Keyed char u8 u32
keyed k = swapped k

lengths : Result String String -> Result usize usize
lengths r = bimap (\s -> s.len ()) (\s -> s.len ()) r

main : ()
main =
  println! \-> "{(checked (Ok 65)) | ?} {(lengths (Err (String::from "ab"))) | ?}"
  _found = keyed $ Pending 7
  ()
```
