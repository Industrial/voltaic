pub fn first(xs: &[u32]) -> u32 {
  *xs.first().unwrap()
}

pub fn halve(n: u32) -> u32 {
  if n % 2 == 1 {
    panic!("odd");
  }
  n / 2
}

pub fn apply(f: &dyn Fn(u32) -> u32, n: u32) -> u32 {
  f(n)
}

pub struct Meters(pub f64);

impl Meters {
  pub fn twice(&self) -> f64 {
    self.0 * 2.0
  }
}

macro_rules! sum {
  ($a:expr, $b:expr) => {
    $a + $b
  };
}

pub fn three() -> u32 {
  sum!(1, 2)
}
