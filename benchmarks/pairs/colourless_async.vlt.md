# The async copy of a colourless function

The async half of a colourless function: the same `retry`, reached with an async callback, is the copy `async fn
retry_async` taking `impl AsyncFn`. `retry_fetch` drives it with the nine-line executor
the run corpus uses, so the state machine is inlined into the function compared. The `.rs`
half is the async copy written by hand.

```voltaic
import core::future::Future
import core::task::{Context, Poll, Waker}

retry_fetch : u32 -> Result u64 String
retry_fetch attempts = block_on $ ~fetched attempts

retry : u32 -> (u32 -> Result u64 String) -> Result u64 String
retry attempts op =
  mut tried = 0
  loop
    got <- op tried
    | got.is_ok () || tried + 1 >= attempts =
      break got
    tried += 1

fetch : async u32 -> Result u64 String
fetch n =
  | n < 2 = Err $ "busy".to_string ()
  | _     = Ok $ u64::from n

fetched : async u32 -> Result u64 String
fetched attempts =
  got <- ~retry attempts fetch
  got

block_on : Future f => f -> f::Output
block_on fut =
  mut boxed = Box::pin fut
  waker     = Waker::noop ()
  mut cx    = Context::from_waker waker
  loop
    | boxed.as_mut ().poll (&mut cx) is Poll::Ready v =
      break v
```
