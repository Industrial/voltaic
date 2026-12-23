//! The hand-written twin of `examples/error_union.vlt.md` (#140): the Rust a
//! programmer writes for the same program, wrapper enums and `From` impls by
//! hand. `tests/error_union.rs` asserts the transpiled example is this code.
#[derive(Debug)]
enum ParseError {
  Blank,
}

#[allow(unused_imports)]
use ParseError::*;

impl std::fmt::Display for ParseError {
  fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
    match self {
      ParseError::Blank => write!(f, "the input is blank"),
    }
  }
}

impl std::error::Error for ParseError {}

#[derive(Debug)]
enum RangeError {
  TooLarge(u16),
}

#[allow(unused_imports)]
use RangeError::*;

impl std::fmt::Display for RangeError {
  fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
    match self {
      RangeError::TooLarge(_0) => write!(f, "{} is out of range", _0),
    }
  }
}

impl std::error::Error for RangeError {}

fn nonblank(text: &str) -> Result<String, ParseError> {
  if text.is_empty() {
    Err(Blank)
  } else {
    Ok(text.trim().to_string())
  }
}

fn number(text: &str) -> Result<u16, std::num::ParseIntError> {
  text.parse()
}

fn bounded(n: u16) -> Result<u16, RangeError> {
  if n > 1000 { Err(TooLarge(n)) } else { Ok(n) }
}

#[derive(Debug)]
enum LoadError {
  Parse(ParseError),
  Range(RangeError),
  ParseInt(std::num::ParseIntError),
}

impl std::fmt::Display for LoadError {
  fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
    match self {
      LoadError::Parse(_0) => write!(f, "{}", _0),
      LoadError::Range(_0) => write!(f, "{}", _0),
      LoadError::ParseInt(_0) => write!(f, "{}", _0),
    }
  }
}

impl std::error::Error for LoadError {}

impl From<ParseError> for LoadError {
  fn from(e: ParseError) -> Self {
    LoadError::Parse(e)
  }
}

impl From<RangeError> for LoadError {
  fn from(e: RangeError) -> Self {
    LoadError::Range(e)
  }
}

impl From<std::num::ParseIntError> for LoadError {
  fn from(e: std::num::ParseIntError) -> Self {
    LoadError::ParseInt(e)
  }
}

fn load(text: &str) -> Result<u16, LoadError> {
  let present = nonblank(text)?;
  let n = number(&present)?;
  let m = bounded(n)?;
  Ok(m * 2)
}

fn checked(n: u16) -> Result<u16, RangeError> {
  Ok(bounded(n)? + 1)
}

#[derive(Debug)]
enum TotalError {
  Load(LoadError),
  Range(RangeError),
}

impl std::fmt::Display for TotalError {
  fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
    match self {
      TotalError::Load(_0) => write!(f, "{}", _0),
      TotalError::Range(_0) => write!(f, "{}", _0),
    }
  }
}

impl std::error::Error for TotalError {}

impl From<LoadError> for TotalError {
  fn from(e: LoadError) -> Self {
    TotalError::Load(e)
  }
}

impl From<RangeError> for TotalError {
  fn from(e: RangeError) -> Self {
    TotalError::Range(e)
  }
}

fn total(text: &str, n: u16) -> Result<u16, TotalError> {
  let a = load(text)?;
  let b = bounded(n)?;
  Ok(a + b)
}

fn shown(r: Result<u16, LoadError>) -> String {
  match r {
    Ok(v) => v.to_string(),
    Err(e) => e.to_string(),
  }
}

fn main() {
  println!("{}", shown(load("21")));
  println!("{}", shown(load("")));
  println!("{}", shown(load("x")));
  println!("{}", shown(load("2000")));
  println!("{}", checked(7).unwrap_or(0));
  println!(
    "{} {}",
    total("4", 3).unwrap_or(0),
    total("4", 5000).unwrap_or(0)
  );
}
