# Colourless async

One function, written once, used with a sync callback and with an async one. `retry`
writes no `async` marker. Its callback `op` carries an effect variable, so Lattice reads
`retry` as `! e`, and each call site instantiates `e` with the row of the function it
passes. The driver writes two copies: `retry` for a sync `op`, and `async fn retry_async`
for an async one, which takes `op` as an `AsyncFn`.
[Doc 107](<../docs/107 - 109 - Colourless Async.md>) is the design.

Every suspension point is written down. `got <- op tried` marks the callback's call: the
async copy keeps it as `.await` and the sync copy drops it. A caller reaches the async
copy only through a marked call, `got <- retry 3 fetch`; an unmarked one is `VLT0707`.

```voltaic
import core::future::Future
import core::task::{Context, Poll, Waker}

type Reply = Result u64 String

retry : u32 -> (u32 -> Reply) -> Reply
retry attempts op =
  mut tried = 0
  loop
    got <- op tried
    | got.is_ok () || tried + 1 >= attempts =
      break got
    tried += 1
```

A colourless function may pass its own callback on: its async copy calls `retry_async`,
and its sync copy calls `retry`.

```voltaic
doubled : (u32 -> Reply) -> Reply
doubled op =
  got <- retry 3 op
  got.map (\n -> n * 2)

flaky : u32 -> Reply
flaky n =
  | n < 2 = Err $ "busy".to_string ()
  | _     = Ok 21

fetch : async u32 -> Reply
fetch n = flaky n

fetched : async Reply
fetched =
  got <- retry 3 fetch
  got

fetched_twice : async Reply
fetched_twice =
  got <- doubled fetch
  got
```

Voltaic provides no executor, so the program brings a small one.

```voltaic
block_on : Future f => f -> f::Output
block_on fut =
  mut boxed = Box::pin fut
  waker     = Waker::noop ()
  mut cx    = Context::from_waker waker
  loop
    | boxed.as_mut ().poll (&mut cx) is Poll::Ready v =
      break v

main : ()
main =
  println! \-> "{(retry 3 flaky) | ?}"
  println! \-> "{(retry 1 flaky) | ?}"
  println! \-> "{(doubled flaky) | ?}"
  println! \-> "{(block_on (fetched ())) | ?}"
  println! \-> "{(block_on (fetched_twice ())) | ?}"
  ()
```
