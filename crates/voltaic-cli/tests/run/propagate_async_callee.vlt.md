# propagate_async_callee

[#764](https://github.com/Industrial/voltaic/issues/764): a call to an `async` function is a future, and only awaiting it gives the `Result`, so passing the call on as a value adds no `?`: `block_on $ fetch n` hands `block_on` the future ([doc 140 §7.2](<../../../../docs/140 - 141 - What Is Implicit.md#72-the-lowering>)).

```voltaic
import core.future.Future
import core.task.{Context, Poll, Waker}

fetch : async u32 -> Result u64 String
fetch n =
  | n < 2 = Err $ "busy".to_string!
  | _     = Ok $ u64.from n

fetched_now : u32 -> Result u64 String
fetched_now n = block_on $ fetch n

block_on : Future f => f -> f::Output
block_on fut =
  mut boxed = Box.pin fut
  waker     = Waker.noop!
  mut cx    = Context.from_waker waker
  loop
    | boxed.as_mut!.poll (&mut cx) is Poll.Ready v =
      break v

main =
  print "{(fetched_now 1) | ?} {(fetched_now 5) | ?}"
```
