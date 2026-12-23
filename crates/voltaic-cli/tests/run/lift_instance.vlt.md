# lift_instance

Doc 103 §6.8, run. `lift = Task::from_future` on a `statement` instance whose
`bind` is `f m.await` makes every `do` at `Task` one `async move` block with
`let p = e.await;` rows, passed to the path the author wrote. A final
`pure x` row is the block's value `x`; any other final row is awaited. The
`do` that is a function's body is lifted too, rather than making the
function `async`. `Task` is a boxed future defined here, so no library is
named, and Voltaic ships no executor, so this file brings the nine-line one.

```voltaic
import core::future::Future
import core::pin::Pin
import core::task::{Context, Poll, Waker}

class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

rust """
  struct Task<A> {{
      run: Pin<Box<dyn Future<Output = A>>>,
  }}

  impl<A: 'static> Task<A> {{
      fn from_future(fut: impl Future<Output = A> + 'static) -> Task<A> {{
          Task {{ run: Box::pin(fut) }}
      }}
  }}

  impl<A> Future for Task<A> {{
      type Output = A;

      fn poll(self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<A> {{
          self.get_mut().run.as_mut().poll(cx)
      }}
  }}
"""

@voltaic::lowering statement lift = Task::from_future
instance Monad Task
  pure a = Task::from_future $ core::future::ready a

  bind m f = f m.await

block_on : Future f => f -> f::Output
block_on fut =
  mut boxed = Box::pin fut
  waker     = Waker::noop ()
  mut cx    = Context::from_waker waker
  loop
    | boxed.as_mut ().poll (&mut cx) is Poll::Ready v =
      break v

ready_task : u32 -> Task u32
ready_task n = Task::from_future $ core::future::ready n

doubled : u32 -> Task u32
doubled n = Task::from_future $ core::future::ready $ n * 2

paired : Task u32 -> Task u32 -> Task (u32, u32)
paired x y = do
  a <- x
  b <- y
  pure (a, b)

chained : u32 -> Task u32
chained n = do
  a <- ready_task n
  one <- pure 1
  b <- doubled a
  doubled $ a + b + one

run : Task u32 -> u32
run task = block_on task

deferred : u32 -> u32
deferred n = run $ do
  a <- ready_task n
  pure $ a * 2

main : ()
main =
  println! \-> "{(block_on (paired (ready_task 7) (ready_task 8))) | ?}"
  println! \-> "{(block_on (chained 5))}"
  println! \-> "{(deferred 21)}"
  ()
```
