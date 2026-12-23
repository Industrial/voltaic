# Async

`async` marks a function or a block, and `x <- f` awaits `f`. Voltaic provides no executor:
`async` passes through to Rust, and the runtime is the program's own choice, so this one
brings a nine-line `block_on`. The last case combines two awaited values, and a lowering
that dropped or reordered one would print a different number.
[Doc 31](<../docs/31 - 39 - Async.md>) is the design and
[doc 30](<../docs/30 - Bind.md>) the meaning of `<-`.

```voltaic
import core::future::Future
import core::task::{Context, Poll, Waker}
```

`block_on` polls a pinned future with a no-op waker until it is ready. It uses only `core`
and `std`: `Box::pin` to pin and `Waker::noop` to wake, with a generic bound, an associated
type, `mut` bindings, `loop` with `break v`, and a path pattern in a condition.

```voltaic
block_on : Future f => f -> f::Output
block_on fut =
  mut boxed = Box::pin fut
  waker     = Waker::noop ()
  mut cx    = Context::from_waker waker
  loop
    | boxed.as_mut ().poll (&mut cx) is Poll::Ready v =
      break v
```

The marker goes after the `:`, before the parameters, as `const` does for a `const fn`.

```voltaic
double : async i32 -> i32
double n = n * 2
```

One `async` function awaits another.

```voltaic
quadruple : async i32 -> i32
quadruple n =
  once <- double n
  twice <- double once
  twice
```

`announce` awaits `noop` with `<- noop ()`, which awaits for the effect alone and binds
nothing.

```voltaic
noop : async ()
noop = ()

announce : async ()
announce =
  <- noop ()
  println! \-> "announced"
  ()
```

Two awaits whose results are added.

```voltaic
combined : async i32
combined =
  a <- double 3
  b <- quadruple 5
  a + b
```

`async` with an indented block is an expression. The block is a future that the caller
awaits.

```voltaic
deferred : async i32
deferred =
  work = async
    n <- double 7
    n + 1
  n <- work
  n
```

`async move` makes the block own what it captures, so the future can outlive the call and
cross threads. Without `move`, rustc reports `E0373` on this line.

```voltaic
owned_len : String -> impl Future<Output = usize> + Send + 'static
owned_len s = async move
  trimmed = s.trim ()
  trimmed.len ()

main : ()
main =
  println! \-> "{(block_on (double 21))}"
  println! \-> "{(block_on (quadruple 2))}"
  println! \-> "{(block_on (combined ()))}"
  println! \-> "{(block_on (deferred ()))}"
  block_on $ announce ()
  name = String::from "voltaic"
  println! \-> "{(block_on (owned_len name))}"
  ()
```
