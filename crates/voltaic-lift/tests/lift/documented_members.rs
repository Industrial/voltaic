// Doc comments on the members of an inherent impl.
#[derive(Debug, Clone, PartialEq)]
pub struct Bag {
  pub items: Vec<i32>,
}

impl Bag {
  /// An empty bag.
  pub fn new() -> Self {
    Bag { items: Vec::new() }
  }

  /// How many items.
  pub fn count(&self) -> usize {
    self.items.len()
  }
}

fn main() {
  let b = Bag::new();
  println!("{}", b.count());
}
