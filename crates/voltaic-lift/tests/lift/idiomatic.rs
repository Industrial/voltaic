use std::num::ParseIntError;

// A `?` chain in a function returning `Result` reads as a `do` block.
pub fn sum(a: &str, b: &str) -> Result<u32, ParseIntError> {
  let x: u32 = a.parse()?;
  let y: u32 = b.parse()?;
  Ok(x + y)
}

pub fn pair(a: &str, b: &str) -> Result<(u32, u32), ParseIntError> {
  let x = a.parse()?;
  let y = b.parse()?;
  Ok((x, y))
}

pub fn first_two(xs: &[u32]) -> Option<u32> {
  let a = xs.first()?;
  let b = xs.get(1)?;
  let total = a + b;
  Some(total)
}

// A `map` and `collect` chain reads as a comprehension.
pub fn doubled(xs: Vec<u32>) -> Vec<u32> {
  let out: Vec<u32> = xs.into_iter().map(|n| n * 2).collect();
  out
}

pub fn odd(xs: Vec<u32>) -> Vec<u32> {
  let out: Vec<_> = xs
    .into_iter()
    .filter_map(|n| if n % 2 == 1 { Some(n) } else { None })
    .collect();
  out
}

// Positional format arguments read as interpolation.
pub fn describe(xs: &[u32], name: &str) -> String {
  println!("{} has {} items", name.trim(), xs.len());
  eprintln!("{:?}", xs.first());
  let shown = format!("<{}>", xs.len());
  println!("{name}: {{braces}} stay");
  shown
}

// A plain name inlines, which is not the same Rust, so this stays as written.
pub fn plain(name: &str) -> String {
  format!("{}", name)
}
