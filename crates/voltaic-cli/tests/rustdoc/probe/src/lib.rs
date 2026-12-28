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

  /// A method with an `impl Fn` argument, which maps to an arrow.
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

/// A generic struct: its field is imported with the struct's variable, by
/// position, as `Wrapper.inner : a`.
pub struct Wrapper<T> {
  /// Imported as `Wrapper.inner : a`.
  pub inner: T,
}

impl<T> Wrapper<T> {
  /// The impl's variable becomes the signature's.
  pub fn wrap(inner: T) -> Self {
    Wrapper { inner }
  }

  /// Imported as `Wrapper.get : &a`: the impl's variable is the struct's
  /// first, and a use reads it from the receiver's arguments.
  pub fn get(&self) -> &T {
    &self.inner
  }

  /// Imported as `Wrapper.into_inner : a`.
  pub fn into_inner(self) -> T {
    self.inner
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

/// An `impl Fn` argument with arguments and a return type is an arrow.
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

/// The same closure, written as a bound on a variable.
pub fn twice<B, F: Fn(u8) -> B>(f: F) -> (B, B) {
  (f(1), f(2))
}

/// Opaque: a closure with no argument keeps no arrow.
pub fn lazily(f: impl Fn() -> u8) -> u8 {
  f()
}

/// An iterator: `next` returns `Option<Self::Item>`, and the impl says what
/// `Item` is, so it is imported as `Countdown.next : Option<u8>`.
pub struct Countdown {
  /// Imported as `Countdown.from : u8`.
  pub from: u8,
}

/// A free function returning the iterator, so a caller has one to call `next` on.
pub fn countdown(from: u8) -> Countdown {
  Countdown { from }
}

impl Iterator for Countdown {
  type Item = u8;

  fn next(&mut self) -> Option<Self::Item> {
    if self.from == 0 {
      None
    } else {
      self.from -= 1;
      Some(self.from)
    }
  }
}

/// A trait with provided methods. An implementor that does not override one
/// is given it by the import, with `Self` and `Self::Reading` substituted.
pub trait Gauge {
  /// What a reading is.
  type Reading;

  /// Required: every impl declares it.
  fn read(&self) -> Self::Reading;

  /// Provided, over the associated type: `Countdown.pair : (u8, u8)`.
  fn pair(&self) -> (Self::Reading, Self::Reading) {
    (self.read(), self.read())
  }

  /// Provided, returning `Self`: `Countdown.same : probe::Countdown`.
  fn same(self) -> Self
  where
    Self: Sized,
  {
    self
  }

  /// Provided, with a variable of its own in the result: a member scheme row.
  fn tagged<T>(&self, tag: T) -> (T, Self::Reading) {
    (tag, self.read())
  }
}

impl Gauge for Countdown {
  type Reading = u8;

  fn read(&self) -> u8 {
    self.from
  }
}

/// A generic implementor that overrides one provided method: the override is
/// the impl's own row, and `same` is still the trait's.
impl<T: Clone> Gauge for Wrapper<T> {
  type Reading = T;

  fn read(&self) -> T {
    self.inner.clone()
  }

  fn pair(&self) -> (T, T) {
    (self.inner.clone(), self.inner.clone())
  }
}
