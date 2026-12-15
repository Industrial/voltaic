use core::future::Future;
use core::pin::Pin;
use core::task::{Context, Poll, Waker};

pub struct Task<A> {
  pub run: Pin<Box<dyn Future<Output = A>>>,
}

impl<A: 'static> Task<A> {
  fn from_future(fut: impl Future<Output = A> + 'static) -> Task<A> {
    Task { run: Box::pin(fut) }
  }
}

impl<A> Future for Task<A> {
  type Output = A;

  fn poll(self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<A> {
    self.get_mut().run.as_mut().poll(cx)
  }
}

pub fn pair_sum(x: u32, y: u32) -> u32 {
  let got = block_on(paired(ready_task(x), ready_task(y)));
  got.0 + got.1
}

pub fn paired(x: Task<u32>, y: Task<u32>) -> Task<(u32, u32)> {
  Task::from_future(async move {
    let a = x.await;
    let b = y.await;
    (a, b)
  })
}

pub fn ready_task(n: u32) -> Task<u32> {
  Task::from_future(core::future::ready(n))
}

pub fn block_on<F>(fut: F) -> F::Output
where
  F: Future,
{
  let mut boxed = Box::pin(fut);
  let waker = Waker::noop();
  let mut cx = Context::from_waker(waker);
  loop {
    if let Poll::Ready(v) = boxed.as_mut().poll(&mut cx) {
      break v;
    }
  }
}
