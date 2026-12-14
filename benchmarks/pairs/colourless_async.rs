use core::future::Future;
use core::task::{Context, Poll, Waker};

pub fn retry_fetch(attempts: u32) -> Result<u64, String> {
  block_on(fetched(attempts))
}

async fn retry_async(
  attempts: u32,
  op: impl AsyncFn(u32) -> Result<u64, String>,
) -> Result<u64, String> {
  let mut tried = 0;
  loop {
    let got = op(tried).await;
    if got.is_ok() || tried + 1 >= attempts {
      break got;
    }
    tried += 1;
  }
}

async fn fetch(n: u32) -> Result<u64, String> {
  if n < 2 {
    Err("busy".to_string())
  } else {
    Ok(u64::from(n))
  }
}

async fn fetched(attempts: u32) -> Result<u64, String> {
  let got = retry_async(attempts, fetch).await;
  got
}

pub fn block_on<F: Future>(fut: F) -> F::Output {
  let mut boxed = Box::pin(fut);
  let waker = Waker::noop();
  let mut cx = Context::from_waker(waker);
  loop {
    if let Poll::Ready(v) = boxed.as_mut().poll(&mut cx) {
      break v;
    }
  }
}
