pub trait Tally {
  fn bump(&mut self, n: u32);
}

pub struct Counter {
  pub total: u32,
}

impl Tally for Counter {
  fn bump(&mut self, n: u32) {
    self.total += n;
  }
}

fn visit(n: u32, tally: &mut impl Tally) {
  tally.bump(n);
  tally.bump(1);
}

pub fn counted(n: u32) -> u32 {
  let mut counter = Counter { total: 0 };
  visit(n, &mut counter);
  counter.total
}
