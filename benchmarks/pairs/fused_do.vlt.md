# A `do` fused into one async block

The same `do` as `closure_chain.vlt.md`, at an instance that says `statement, lift =
Task::from_future`. Its `bind` is `f m.await`, so the rows are `let p = e.await;` inside
one `async move` block, the final `pure (a, b)` is the block's value `(a, b)`, and the
block is passed to the path the author wrote. That is the `.rs` half's text, and
`zero_cost.rs` asserts the whole optimised module identical, since the cost a closure
chain adds lives in `poll` functions the compared function never inlines. [Doc 103
§6.8](<../../docs/103 - 105 - Specialised Classes.md>) is the design.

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

pair_sum : u32 -> u32 -> u32
pair_sum x y =
  got = block_on $ paired (ready_task x) $ ready_task y
  got.0 + got.1

paired : Task u32 -> Task u32 -> Task (u32, u32)
paired x y = do
  a <- x
  b <- y
  pure (a, b)

ready_task : u32 -> Task u32
ready_task n = Task::from_future $ core::future::ready n

block_on : Future f => f -> f::Output
block_on fut =
  mut boxed = Box::pin fut
  waker     = Waker::noop ()
  mut cx    = Context::from_waker waker
  loop
    | boxed.as_mut ().poll (&mut cx) is Poll::Ready v =
      break v
```
