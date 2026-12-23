# option_closure

The three monad laws over `instance Monad Option`, a `closure` instance.

Each side of each law is a template, so what runs is the copy the
specialiser wrote at `Option`, not the template. Every line `main` prints is
one sample: a law, its left side and its right side, which `laws.rs`
requires to be equal. `doubled` overflows and `lowered` underflows, so the
samples reach both `Some` and `None`.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering closure
instance Monad Option
  pure a = Some a

  bind m f = m.and_then f

left_bound : Monad m => u8 -> (impl Fn(u8) -> m u8) -> m u8
left_bound a f = do
  x <- pure a
  f x

left_applied : Monad m => u8 -> (impl Fn(u8) -> m u8) -> m u8
left_applied a f = f a

right_bound : Monad m => m u8 -> m u8
right_bound m = do
  x <- m
  pure x

assoc_nested : Monad m => m u8 -> (impl Fn(u8) -> m u8) -> (impl Fn(u8) -> m u8) -> m u8
assoc_nested m f g = do
  y <- do
    x <- m
    f x
  g y

assoc_flat : Monad m => m u8 -> (impl Fn(u8) -> m u8) -> (impl Fn(u8) -> m u8) -> m u8
assoc_flat m f g = do
  x <- m
  y <- f x
  g y

doubled : u8 -> Option u8
doubled n = n.checked_mul 2

lowered : u8 -> Option u8
lowered n = n.checked_sub 1

main : ()
main =
  println! \-> "left identity | {(left_bound 3 doubled) | ?} | {(left_applied 3 doubled) | ?}"
  println! \-> "left identity | {(left_bound 200 doubled) | ?} | {(left_applied 200 doubled) | ?}"
  println! \-> "left identity | {(left_bound 0 lowered) | ?} | {(left_applied 0 lowered) | ?}"
  println! \-> "right identity | {(right_bound (Some 3)) | ?} | {(Some 3u8) | ?}"
  println! \-> "right identity | {(right_bound (lowered 0)) | ?} | {(lowered 0) | ?}"
  println! \-> "associativity | {(assoc_nested (Some 3) doubled lowered) | ?} | {(assoc_flat (Some 3) doubled lowered) | ?}"
  println! \-> "associativity | {(assoc_nested (Some 200) doubled lowered) | ?} | {(assoc_flat (Some 200) doubled lowered) | ?}"
  println! \-> "associativity | {(assoc_nested (Some 0) lowered doubled) | ?} | {(assoc_flat (Some 0) lowered doubled) | ?}"
  println! \-> "associativity | {(assoc_nested None doubled lowered) | ?} | {(assoc_flat None doubled lowered) | ?}"
  ()
```
