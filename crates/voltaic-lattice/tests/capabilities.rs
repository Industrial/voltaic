//! User-declared effects, #135 (`docs/114 - 116 - User-Declared Effects.md` §3).
//!
//! A user effect is a capability Lattice infers beside the row, never a member
//! of it: the row's alphabet stays closed at seven, and the set of effects a
//! function needs is a first-order fixed point over the file's call graph.

use std::path::Path;
use voltaic_lattice::{ALPHABET, Judgement, judgement_of, narrows, solve_with, walk};
mod support;

use support::parse_source;

fn fixture() -> String {
  let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/capabilities/effects.vlt.md");
  read_page(&path).unwrap_or_else(|e| panic!("{}: {e}", path.display()))
}

/// Each definition's `needs`, by name.
fn needs_of(name: &str) -> Vec<String> {
  let program = parse_source(&fixture()).expect("the fixture should parse");
  let report = walk(&program);
  report
    .find(name)
    .unwrap_or_else(|| panic!("`{name}` should be defined"))
    .needs
    .clone()
}

#[test]
fn an_operation_called_by_its_bare_name_is_a_need() {
  assert_eq!(needs_of("greet"), vec!["Log".to_string()]);
}

#[test]
fn needs_reach_through_calls_and_loops() {
  let both = vec!["Log".to_string(), "Tally".to_string()];
  assert_eq!(needs_of("visit"), both);
  assert_eq!(needs_of("visits"), both, "the call sits inside a loop");
}

#[test]
fn a_function_under_its_own_handler_needs_nothing() {
  assert!(needs_of("quiet").is_empty(), "{:?}", needs_of("quiet"));
}

#[test]
fn a_local_named_like_an_operation_shadows_it() {
  assert!(
    needs_of("shadowed").is_empty(),
    "{:?}",
    needs_of("shadowed")
  );
}

#[test]
fn a_need_is_not_a_row_member() {
  let program = parse_source(&fixture()).expect("the fixture should parse");
  let report = walk(&program);
  let greet = report.find("greet").expect("greet");
  assert!(!greet.row.to_string().contains("Log"), "{}", greet.row);
  assert_eq!(ALPHABET, 7, "doc 86 §5.1 closes the alphabet at seven");
}

#[test]
fn the_judgement_prints_needs_beside_the_row_and_reads_them_back() {
  let program = parse_source(&fixture()).expect("the fixture should parse");
  let report = walk(&program);
  let outcome = solve_with(&report.store, &report.known);
  let shown = judgement_of(report.find("visit").expect("visit"), &outcome);
  assert!(shown.contains(" needs Log, Tally"), "{shown}");
  let read = Judgement::read(&shown);
  assert_eq!(read.needs, vec!["Log".to_string(), "Tally".to_string()]);
  assert_eq!(read.ty, "String -> ()");
}

#[test]
fn gaining_a_need_narrows_a_judgement() {
  assert!(narrows(
    "String -> () @ name shared",
    "String -> () needs Log @ name shared"
  ));
  assert!(!narrows(
    "String -> () needs Log @ name shared",
    "String -> () @ name shared"
  ));
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
