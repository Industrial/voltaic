use std::fmt::Display;

#[derive(Debug, Clone)]
pub struct Pair<T, U> {
  pub first: T,
  pub second: U,
}

#[derive(Debug, Clone)]
pub enum Maybe<T> {
  Nothing,
  Just(T),
}

#[derive(Debug)]
pub struct Holder {
  items: Vec<u32>,
}

#[derive(Debug)]
pub struct Seed(Vec<u32>);

pub type Grid<T> = Vec<Vec<T>>;

impl From<Seed> for Holder {
  fn from(seed: Seed) -> Self {
    Holder { items: seed.0 }
  }
}

impl Iterator for Holder {
  type Item = u32;

  fn next(&mut self) -> Option<u32> {
    self.items.pop()
  }
}

impl std::fmt::Display for Holder {
  fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
    let count = self.items.len();
    write!(f, "holder of {count}")
  }
}

impl<T: Clone, U> Pair<T, U> {
  pub const SIDES: usize = 2;

  pub fn left(&self) -> T {
    self.first.clone()
  }

  pub fn swap(self) -> Pair<U, T> {
    Pair {
      first: self.second,
      second: self.first,
    }
  }
}

impl<T: Display> Display for Maybe<T> {
  fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
    match self {
      Maybe::Just(held) => write!(f, "just {held}"),
      Maybe::Nothing => write!(f, "nothing"),
    }
  }
}

impl std::error::Error for Seed {}

impl Display for Seed {
  fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
    write!(f, "seed")
  }
}

pub fn widen<U: From<T>, T>(x: T) -> U {
  x.into()
}

pub fn largest<'a, T>(xs: &'a [T]) -> &'a T
where
  T: PartialOrd,
{
  &xs[0]
}

pub const fn twice(x: u32) -> u32 {
  x * 2
}

const fn halve(x: u32) -> u32 {
  x / 2
}

pub async fn ready(n: u32) -> u32 {
  halve(n)
}

pub unsafe fn first_byte(bytes: &[u8]) -> u8 {
  bytes[0]
}

pub fn apply(f: Box<dyn Fn(u32) -> u32>, g: impl Fn(u32) -> u32, x: u32) -> impl Display {
  f(g(x))
}

// A lifetime parameter on a type has no `data` spelling, so this is kept.
#[derive(Debug)]
pub struct Named<'a> {
  name: &'a str,
}

impl<'a> Named<'a> {
  pub fn name(&self) -> &'a str {
    self.name
  }
}
