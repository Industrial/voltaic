# Written async markers

`double` awaits nothing, so its marker becomes `@async` above the signature, which keeps
the `! async` its sidecar publishes (#688, #520). `quadruple` awaits `double`, so
its marker goes. `work = async` becomes `@async` above `work =`.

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

double : async i32 -> i32
double n = n * 2

quadruple : async i32 -> i32
quadruple n =
  once <- double n
  twice <- double once
  twice

deferred : async i32
deferred =
  work = async
    n <- double 7
    n + 1
  n <- work
  n

main : ()
main =
  println! \-> "{(block_on (quadruple 5))} {(block_on deferred)}"
  ()
```
