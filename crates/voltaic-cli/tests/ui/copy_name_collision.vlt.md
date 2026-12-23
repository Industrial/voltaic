# Two template copies with one name

A copy is named `__vlt_<template>_<constructor snake>`, so `t` at `PX` and `t_p` at `X`
both spell `__vlt_t_p_x`. Two functions of one name are rustc's `E0428`; `VLT0129` refuses
the second pair at the call that made it, rather than renaming a copy the author never
sees.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

data PX
  value (Option a)


and_then : Self -> impl FnOnce(a) -> PX b -> PX b
and_then (it PX a) f =
  | it.value is Some v =
    f v
  | it.value is None =
    PX {
      value = None,
    }

data X
  value (Option a)


and_then : Self -> impl FnOnce(a) -> X b -> X b
and_then (it X a) f =
  | it.value is Some v =
    f v
  | it.value is None =
    X {
      value = None,
    }

@voltaic::lowering closure
instance Monad PX
  pure a = PX {
    value = Some a,
  }
  bind m f = m.and_then f

@voltaic::lowering closure
instance Monad X
  pure a = X {
    value = Some a,
  }
  bind m f = m.and_then f

t : Monad m => m a -> m a
t ma = do
  a <- ma
  pure a

t_p : Monad m => m a -> m a
t_p ma = do
  a <- ma
  pure a

first : PX u8
first = t (PX {
  value = Some 1,
})

second : X u8
second = t_p (X {
  value = Some 2,
})

main : ()
main =
  println! \-> "{first.value | ?} {second.value | ?}"
  ()
```
