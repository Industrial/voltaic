# async_block_deferred

#520 (doc 140 §9.1): a block that is a future value takes `@async` above its binding.
`work` is not evaluated where it stands; it is awaited later, and `deferred`, which
awaits it, is inferred `async`.

```voltaic
import core::future::Future
import core::task::{Context, Poll, Waker}

block_on : Future f => f -> f::Output
block_on fut =
  mut boxed = Box::pin fut
  waker     = Waker::noop ()
  mut cx    = Context::from_waker waker
  loop
    | boxed.as_mut ().poll (&mut cx) is Poll::Ready v =
      break v

@async
double : i32 -> i32
double n = n * 2

deferred : i32
deferred =
  @async
  work =
    n <- double 7
    n + 1
  print "before"
  n <- work
  n

main =
  print "{(block_on deferred)}"
```
