# A `do` as a closure chain

The baseline for `fused_do.vlt.md`: a `closure` instance over a stand-in effect type built
from a future, against the same `do` written by hand as one `async` block. `Task` is a
boxed future, defined here in Rust so the pair names no library. The closure form writes
`x.flat_map(move |a| y.flat_map(move |b| pure (a, b)))`, which builds one boxed future per
bind and one for `pure`; the `.rs` half is one state machine, `fused_do.rs` verbatim. The
two are not the same program at `-O`, and `zero_cost.rs` asserts that they differ. [Doc
103 §6.8](<../../docs/103 - 105 - Specialised Classes.md>) has the numbers.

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

      fn flat_map<B: 'static>(self, f: impl FnOnce(A) -> Task<B> + 'static) -> Task<B> {{
          Task::from_future(async move {{ f(self.await).await }})
      }}
  }}

  impl<A> Future for Task<A> {{
      type Output = A;

      fn poll(self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<A> {{
          self.get_mut().run.as_mut().poll(cx)
      }}
  }}
"""

@voltaic::lowering closure
instance Monad Task
  pure a = Task::from_future $ core::future::ready a

  bind m f = m.flat_map f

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
