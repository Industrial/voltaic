// An array argument to a method is bracketed, so it is not read as indexing.
fn main() {
  let mut v: Vec<i32> = Vec::new();
  v.extend([1, 2]);
  println!("{}", v.len());
}
