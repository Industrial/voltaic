//! `voltaic_driver::implicit_marks`, what the language server shows as inlay hints for
//! the borrows, `mut` and `move` the emitter infers (doc 141 §2; #514, #518, #519).
//!
//! `tests/implicit_marks/marks.vlt.md` holds one of each, and a `mut` that is written,
//! which gets none. Each mark is checked by the text at its offset, so the expectation
//! does not depend on the page's layout.

use std::path::{Path, PathBuf};

fn fixture() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/implicit_marks/marks.vlt.md")
}

fn marks() -> (String, Vec<(usize, String, &'static str)>) {
  let path = fixture();
  let source = std::fs::read_to_string(&path).expect("should read the fixture");
  let found = voltaic_driver::implicit_marks(&path, &source);
  (source, found)
}

fn at(source: &str, offset: usize) -> &str {
  let rest = &source[offset..];
  let end = rest
    .find(|c: char| !(c.is_alphanumeric() || c == '_'))
    .unwrap_or(rest.len());
  if end == 0 { &rest[..1] } else { &rest[..end] }
}

#[test]
fn each_inferred_borrow_is_marked_before_its_argument() {
  let (source, found) = marks();
  let borrows: Vec<(&str, &str)> = found
    .iter()
    .filter(|m| m.1.starts_with('&'))
    .map(|m| (m.1.as_str(), at(&source, m.0)))
    .collect();
  assert_eq!(borrows, vec![("&mut ", "xs"), ("&", "xs")], "{found:?}");
}

#[test]
fn each_inferred_mut_is_marked_before_its_binder_and_a_written_one_is_not() {
  let (source, found) = marks();
  let muts: Vec<&str> = found
    .iter()
    .filter(|m| m.1 == "mut ")
    .map(|m| at(&source, m.0))
    .collect();
  assert_eq!(muts, vec!["xs", "n"], "{found:?}");
}

#[test]
fn an_inferred_move_is_marked_before_its_closure() {
  let (source, found) = marks();
  let moves: Vec<&str> = found
    .iter()
    .filter(|m| m.1 == "move ")
    .map(|m| at(&source, m.0))
    .collect();
  assert_eq!(moves.len(), 1, "{found:?}");
  assert!(
    source[found.iter().find(|m| m.1 == "move ").unwrap().0..].starts_with("x ->")
      || source[found.iter().find(|m| m.1 == "move ").unwrap().0..].starts_with("(x ->"),
    "{found:?}"
  );
}
