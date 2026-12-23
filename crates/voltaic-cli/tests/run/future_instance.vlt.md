# future_instance

Doc 103 §6.7, run. `Future` is a trait, so an instance over it is the same
special case as `Iterator`: a copy's `m<x>` is `impl Future<Output = X>`. Its
`bind` is `f m.await` under `statement`: a `do` that is a function's body makes
the function `async` and returns the output, a template copy is an
`async fn`, and a `do` anywhere else is an `async move` block. Voltaic ships
no executor, so this file brings the nine-line one from `examples/async.vlt`.

```voltaic
import core::future::Future
import core::task::{Context, Poll, Waker}

class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Future
  pure a = std::future::ready a

  bind m f = f m.await

block_on : Future f => f -> f::Output
block_on fut =
  mut boxed = Box::pin fut
  waker     = Waker::noop ()
  mut cx    = Context::from_waker waker
  loop
    | boxed.as_mut ().poll (&mut cx) is Poll::Ready v =
      break v

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

paired : u8 -> impl Future<Output = (u8, char)>
paired n = both (std::future::ready n) $ std::future::ready 'x'

summed : u32 -> impl Future<Output = u32>
summed n = do
  a <- std::future::ready n
  b <- std::future::ready $ n + 1
  pure $ a + b

run : impl Future<Output = u32> -> u32
run fut = block_on fut

deferred : u32 -> u32
deferred n = run $ do
  a <- std::future::ready n
  pure $ a * 2

main : ()
main =
  println! \-> "{(block_on (paired 7)) | ?}"
  println! \-> "{(block_on (summed 20))}"
  println! \-> "{(deferred 21)}"
  ()
```
