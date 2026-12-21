// What milestone 1 cannot write is kept verbatim, and reported.
use std::fmt;

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Celsius(f64);

impl fmt::Display for Celsius {
  fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
    write!(f, "{}C", self.0)
  }
}

pub struct Plain {
  pub n: u32,
}

fn largest<T: PartialOrd + Copy>(xs: &[T]) -> T {
  let mut best = xs[0];
  for x in xs {
    if *x > best {
      best = *x;
    }
  }
  best
}

fn parse(text: &str) -> Option<i32> {
  let n = text.trim().parse::<i32>().ok()?;
  let doubled = n * 2;
  Some(doubled)
}

fn main() {
  let c = Celsius(21.5);
  println!("{c}");
  let p = Plain { n: 3 };
  println!("{}", p.n);
  println!("{}", largest(&[3, 9, 4]));
  println!("{:?}", parse(" 21 "));
}
