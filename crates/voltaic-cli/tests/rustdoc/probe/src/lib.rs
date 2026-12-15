//! The dependency `sig_import.rs` imports: one item per row of doc 112 §3's
//! mapping table, the ones that map and the ones that stay opaque.

use std::fmt::Display;

/// A plain struct: its fields and associated functions are imported.
pub struct Point {
  /// Imported as `Point.x : f64`.
  pub x: f64,
  /// Imported as `Point.y : f64`.
  pub y: f64,
}

impl Point {
  /// An associated function returning `Self`.
  pub fn new(x: f64, y: f64) -> Self {
    Point { x, y }
  }

  /// An associated function with no argument.
  pub fn origin() -> Point {
    Point { x: 0.0, y: 0.0 }
  }

  /// A method: listed as a member, typed by a later leaf.
  pub fn norm(&self) -> f64 {
    (self.x * self.x + self.y * self.y).sqrt()
  }
}

/// A generic struct: its field is generic, so it is not imported.
pub struct Wrapper<T> {
  /// Opaque: the field's type is a variable of the struct.
  pub inner: T,
}

impl<T> Wrapper<T> {
  /// The impl's variable becomes the signature's.
  pub fn wrap(inner: T) -> Self {
    Wrapper { inner }
  }
}

/// Re-exported at the root, so its shortest public path is `Circle`.
pub mod shapes {
  /// A struct reached through a module and a re-export.
  pub struct Circle {
    /// Imported as `Circle.r : f64`.
    pub r: f64,
  }

  impl Circle {
    /// Returns the crate's own type, written with the crate's name.
    pub fn unit() -> Circle {
      Circle { r: 1.0 }
    }
  }
}

pub use shapes::Circle;

/// An enum: its associated functions are imported.
pub enum Shape {
  /// One variant.
  Round,
  /// Another.
  Square,
}

impl Shape {
  /// An associated function of an enum.
  pub fn sides(n: u8) -> Shape {
    if n == 0 { Shape::Round } else { Shape::Square }
  }
}

/// A free function over a borrowed string.
pub fn parse(s: &str) -> Option<u64> {
  s.parse().ok()
}

/// Two variables, one tuple.
pub fn pair<A, B>(a: A, b: B) -> (A, B) {
  (a, b)
}

/// Prelude types are written bare.
pub fn names(points: Vec<Point>) -> Vec<String> {
  points.iter().map(|p| p.x.to_string()).collect()
}

/// A slice and an array.
pub fn total(bytes: &[u8], extra: [u8; 4]) -> usize {
  bytes.len() + extra.len()
}

/// Opaque: an `impl Trait` argument.
pub fn apply(f: impl Fn(u8) -> u8) -> u8 {
  f(1)
}

/// Opaque: a trait object.
pub fn shown(x: &dyn Display) -> String {
  x.to_string()
}

/// Opaque: an `async fn` returns a future.
pub async fn later() -> u8 {
  1
}

/// Opaque: an associated-type projection.
pub fn first<I: Iterator>(mut it: I) -> Option<I::Item> {
  it.next()
}

/// Opaque: a standard type outside the prelude.
pub fn exists(p: &std::path::Path) -> bool {
  p.exists()
}

/// Opaque: `!`.
pub fn halt() -> ! {
  panic!("halt")
}
