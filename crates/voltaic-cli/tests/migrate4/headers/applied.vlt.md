# An instance of a kinded class over a partly applied type

`class Bifunctor p` applies `p` to two arguments, so `Tagged t` fills it with `Tagged`'s
last argument left free. A block under `data Tagged` cannot say `t`, so the top level is
the instance's home, `instance` with the word deleted
([#779](<../../../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>)).
The parser reads `Bifunctor (Tagged t)` there as the instance it was, so the Rust is byte
for byte what it was (#523). `Bifunctor Result` is a foreign type's, and loses the word too.

```voltaic
@derive Debug
data Tagged
  = Value a
  | Failed b
  | Note t

class Bifunctor p
  bimap : (a -> b) -> (c -> d) -> p a c -> p b d

instance Bifunctor Result
  bimap f _g (Ok a)  = Ok $ f a
  bimap _f g (Err e) = Err $ g e

instance Bifunctor (Tagged t)
  bimap f _g (Value a)  = Value $ f a
  bimap _f g (Failed c) = Failed $ g c
  bimap _f _g (Note t)  = Note t

widened : Bifunctor p => p u8 u8 -> p u16 u16
widened x = bimap (\a -> u16::from a + 1) (\e -> u16::from e * 2) x

tagged : Tagged u8 u8 u32 -> Tagged u16 u16 u32
tagged x = widened x

main : ()
main =
  failed : Result u8 u8 = Err 4
  println! \-> "{:?} {:?}" \-> widened failed \-> tagged $ Value 1
  ()
```
