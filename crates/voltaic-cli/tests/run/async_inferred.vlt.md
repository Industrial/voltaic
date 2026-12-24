# async_inferred

#520 (doc 140 §9.1): `async` is inferred from what a function awaits. `double` awaits
nothing and must still be async, so it takes `@async`; `quadruple` awaits `double` and
`combined` awaits `quadruple`, and neither writes the marker.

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

quadruple : i32 -> i32
quadruple n =
  once <- double n
  twice <- double once
  twice

combined : i32
combined =
  a <- double 3
  b <- quadruple 5
  a + b

main =
  print "{(block_on (double 21))} {(block_on (quadruple 5))} {(block_on combined)}"
```
