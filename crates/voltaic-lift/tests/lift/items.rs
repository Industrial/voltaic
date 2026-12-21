// A small program, lifted by hand-checking.
use std::collections::HashMap;

/// A point on the plane.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Point {
  pub x: i64,
  pub y: i64,
}

impl Point {
  pub fn new(x: i64, y: i64) -> Self {
    Point { x, y }
  }

  pub fn norm(&self) -> i64 {
    self.x * self.x + self.y * self.y
  }

  fn shift(&mut self, dx: i64) {
    self.x += dx;
  }
}

#[derive(Debug, Clone, PartialEq)]
enum Shape {
  Circle(f64),
  Rect { w: f64, h: f64 },
  Empty,
}

fn area(s: &Shape) -> f64 {
  match s {
    Shape::Circle(r) => 3.0 * r * r,
    Shape::Rect { w, h } => w * h,
    Shape::Empty => 0.0,
  }
}

fn classify(n: i32) -> &'static str {
  if n < 0 {
    "negative"
  } else if n == 0 {
    "zero"
  } else {
    "positive"
  }
}

fn total(xs: &[i32]) -> i32 {
  let mut sum = 0;
  for x in xs {
    // skip the negatives
    if *x < 0 {
      continue;
    }
    sum += x;
  }
  sum
}

fn count_words(text: &str) -> HashMap<String, usize> {
  let mut counts = HashMap::new();
  for word in text.split_whitespace() {
    *counts.entry(word.to_string()).or_insert(0) += 1;
  }
  counts
}

fn main() {
  let mut p = Point::new(3, 4);
  p.shift(1);
  println!("{}", p.norm());
  let shapes = vec![
    Shape::Circle(1.0),
    Shape::Rect { w: 2.0, h: 3.0 },
    Shape::Empty,
  ];
  let mut i = 0;
  while i < shapes.len() {
    println!("{:?} {}", shapes[i], area(&shapes[i]));
    i += 1;
  }
  println!("{}", classify(-2));
  println!("{}", total(&[1, -2, 3]));
  let counts = count_words("a b a");
  println!("{}", counts["a"]);
}
