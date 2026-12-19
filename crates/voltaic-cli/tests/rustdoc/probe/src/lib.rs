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

  /// A method: imported as `Point.norm : f64`, its return type.
  pub fn norm(&self) -> f64 {
    (self.x * self.x + self.y * self.y).sqrt()
  }

  /// A method with an argument: typed by what it returns.
  pub fn scaled(&self, k: f64) -> Point {
    Point {
      x: self.x * k,
      y: self.y * k,
    }
  }

  /// Opaque: a method whose argument has no rank-1 image is left out.
  pub fn shown(&self, f: impl Fn(f64) -> String) -> String {
    f(self.x)
  }
}

/// A trait the crate defines: its methods are imported on each type that
/// implements it.
pub trait Area {
  /// Imported as `Circle.area : f64`.
  fn area(&self) -> f64;
}

impl Area for Circle {
  fn area(&self) -> f64 {
    3.0 * self.r * self.r
  }
}

/// A second trait with a method of the same name as `Area`'s, so `area` on a
/// type with both is ambiguous and is left out.
pub trait Surface {
  /// Implemented for `Point` beside `Area`.
  fn area(&self) -> f64;
}

impl Area for Point {
  fn area(&self) -> f64 {
    0.0
  }
}

impl Surface for Point {
  fn area(&self) -> f64 {
    0.0
  }
}

/// An error type with two conversions into it: one from the crate's own
/// type, which is written down, and one from a standard type outside the
/// prelude, which has no path here and is written as `*`.
pub struct ProbeError;

impl From<Shape> for ProbeError {
  fn from(_: Shape) -> Self {
    ProbeError
  }
}

impl From<std::num::ParseIntError> for ProbeError {
  fn from(_: std::num::ParseIntError) -> Self {
    ProbeError
  }
}

/// An error type with no conversion into it at all.
pub struct Refused;

/// A fallible function whose error is `Shape`.
pub fn classify(n: u8) -> Result<u8, Shape> {
  if n == 0 { Err(Shape::Round) } else { Ok(n) }
}

/// A fallible function whose error is `ProbeError`.
pub fn checked(n: u8) -> Result<u8, ProbeError> {
  if n == 0 { Err(ProbeError) } else { Ok(n) }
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

  /// Opaque: a method's row is its return type alone, which has no scheme to
  /// quantify the impl's variable in.
  pub fn get(&self) -> &T {
    &self.inner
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
