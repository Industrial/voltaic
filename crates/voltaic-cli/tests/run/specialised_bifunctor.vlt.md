# specialised_bifunctor

Doc 115 §3, run. `class Bifunctor p` applies its parameter to two
arguments, so `p` has kind `* -> * -> *`. Each instance's `bimap` is copied
once per constructor it is called at, `__vlt_bimap_result` and
`__vlt_bimap_tagged`, and the template `widened` is copied the same way,
through `twice`, which calls it. `Tagged`'s remaining argument `t` stays a
generic of its copies.

```voltaic
@derive Debug
data Tagged
  = Value a
  | Failed b
  | Note t

class Bifunctor p
  bimap : (a -> b) -> (c -> d) -> p a c -> p b d

-- erased instance: its `bimap` is copied, and this comment moves onto the copy.
instance Bifunctor Result
  -- each side is mapped by its own function
  bimap f _g (Ok a)  = Ok $ f a
  bimap _f g (Err e) = Err $ g e

instance Bifunctor (Tagged t)
  bimap f _g (Value a)  = Value $ f a
  bimap _f g (Failed c) = Failed $ g c
  bimap _f _g (Note t)  = Note t

widened : Bifunctor p => p u8 u8 -> p u16 u16
widened x = bimap (\a -> u16::from a + 1) (\e -> u16::from e * 2) x

twice : Bifunctor p => p u8 u8 -> p u16 u16
twice x = widened x

direct : Result u8 String -> Result u16 usize
direct r = bimap (\a -> u16::from a) (\e -> e.len ()) r

tagged : Tagged u8 u8 u32 -> Tagged u16 u16 u32
tagged x = twice x

main : ()
main =
  println! \-> "{(direct (Ok 1)) | ?} {(direct (Err (String::from "abc"))) | ?}"
  failed : Result u8 u8 = Err 4
  println! \-> "{(widened failed) | ?}"
  println! \-> "{(tagged (Value 1)) | ?} {(tagged (Failed 2)) | ?} {(tagged (Note 3)) | ?}"
  ()
```
