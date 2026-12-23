# A resumable `do`

A `do` under the `resumable` lowering, a state enum and a `step`, driven to its end. The
`.rs` half is the same block under the closure lowering over a deferred effect, the only
other way the block can be held between two binds. This pair is measured, not gated as
equal: `the_resumable_step_allocates_nothing` asserts what differs. [Doc 125
§6](<../../docs/125 - 127 - Resumable Do.md>) is the design.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering resumable derives "Clone Copy"
instance Monad Checkout
  pure a = a

  bind m f = f m

price : u64 -> u64
price n = n * 3

checkout : u64 -> Checkout u64
checkout count = do
  base <- price count
  taxed <- base + base / 10
  pure $ taxed + base

run_checkout : u64 -> u64
run_checkout count =
  mut state = checkout count
  loop
    | state is Checkout::Done value =
      return value
    state := state.step ()
```
