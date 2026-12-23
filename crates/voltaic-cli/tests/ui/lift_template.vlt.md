# A template at a `lift` instance

A template is not copied at a `lift` instance. Its copy would pass an `async` block
holding the copy's generic values to the author's `lift`, whose bounds on them (`'static`
here) nothing in the template or the instance writes, so rustc would reject a function the
author never wrote.

```voltaic
import core::future::Future
import core::pin::Pin
import core::task::{Context, Poll}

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

ready_task : u32 -> Task u32
ready_task n = Task::from_future $ core::future::ready n

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

paired : Task (u32, u32)
paired = both (ready_task 1) $ ready_task 2

main : ()
main =
  println! \-> "unreachable"
  ()
```
