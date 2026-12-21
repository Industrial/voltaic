// `--idiomatic` reports what it kept the same way.
fn total(a: &str, b: &str) -> Option<u32> {
  let x = a.parse::<u32>().ok()?;
  let y: u32 = b.trim().parse().ok()?;
  println!("{} and {}", x + 1, y + 1);
  Some(x + y)
}
