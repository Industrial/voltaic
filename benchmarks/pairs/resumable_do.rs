pub struct Later<A> {
  run: Box<dyn FnOnce() -> A>,
}

impl<A: 'static> Later<A> {
  fn now(value: A) -> Later<A> {
    Later {
      run: Box::new(move || value),
    }
  }

  fn and_then<B: 'static>(self, f: impl FnOnce(A) -> Later<B> + 'static) -> Later<B> {
    Later {
      run: Box::new(move || (f((self.run)()).run)()),
    }
  }
}

fn price(n: u64) -> u64 {
  n * 3
}

fn checkout(count: u64) -> Later<u64> {
  Later::now(price(count)).and_then(move |base| {
    Later::now(base + base / 10).and_then(move |taxed| Later::now(taxed + base))
  })
}

pub fn run_checkout(count: u64) -> u64 {
  (checkout(count).run)()
}
