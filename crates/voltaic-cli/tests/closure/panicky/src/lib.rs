//! A dependency with a known panic, and a macro whose expansion Voltaic does not read.

pub fn first(xs: &[u32]) -> u32 {
  *xs.first().unwrap()
}

macro_rules! sum {
  ($a:expr, $b:expr) => {
    $a + $b
  };
}

pub fn three() -> u32 {
  sum!(1, 2)
}
