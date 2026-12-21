//! A macro with one fixed result type is typed where its body is visible (#615).
//!
//! `format!` is a `String`, `concat!` and `stringify!` are `&str`, and `vec!` is
//! a `Vec` of its elements, so a function returning one needs no signature.
//!
//! Every fixture is a file under `tests/macros/`.

use std::path::PathBuf;

use voltaic_lattice::{Outcome, Report, solve_with, walk};
use voltaic_parser::parse_source;

fn solved() -> (Report, Outcome) {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/macros/typed.vlt");
  let source = std::fs::read_to_string(&path).expect("the fixture should be readable");
  let program = parse_source(&source).expect("the fixture should parse");
  let found = walk(&program);
  let outcome = solve_with(&found.store, &found.known);
  (found, outcome)
}

fn judged(name: &str) -> String {
  let (found, outcome) = solved();
  found
    .find(name)
    .expect("the definition")
    .judged(&outcome)
    .to_string()
}

#[test]
fn format_is_a_string() {
  assert_eq!(judged("formatted"), "i32 -> String");
}

#[test]
fn concat_and_stringify_are_str_references() {
  assert_eq!(judged("joined"), "i32 -> &str");
  assert_eq!(judged("spelled"), "i32 -> &str");
}

#[test]
fn vec_is_a_vec_of_its_elements() {
  assert_eq!(judged("listed"), "i32 -> Vec<i32>");
}
