//! Inline modules: a function inside `module db` is inferred, and published
//! under its path (#603).
//!
//! Lattice used to skip `Item::Module`, so such a function had no judgement
//! at all and the driver emitted whatever was written. A module is now walked
//! as a program of its own, since nothing outside it is in scope inside, and
//! what it resolves is in scope outside as `db::name`.
//!
//! The fixture is a file under `tests/modules/`.

use std::path::PathBuf;

use voltaic_lattice::{Outcome, Report, solve_with, walk};
use voltaic_parser::parse_source;

fn solved() -> (Report, Outcome) {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/modules/nested.vlt.md");
  let source = read_page(&path).expect("the fixture should be readable");
  let found = walk(&parse_source(&source).expect("the fixture should parse"));
  let outcome = solve_with(&found.store, &found.known);
  (found, outcome)
}

fn judged(found: &Report, outcome: &Outcome, name: &str) -> String {
  found
    .find(name)
    .unwrap_or_else(|| panic!("`{name}` should be a definition"))
    .judged(outcome)
    .to_string()
}

#[test]
fn a_function_inside_a_module_is_inferred_under_its_path() {
  let (found, outcome) = solved();
  assert_eq!(judged(&found, &outcome, "db::next"), "u32 -> u32");
  assert_eq!(judged(&found, &outcome, "db::triple"), "u32 -> u32");
}

#[test]
fn a_nested_module_is_walked_too() {
  let (found, outcome) = solved();
  assert_eq!(judged(&found, &outcome, "db::deep::more"), "u64 -> u64");
}

#[test]
fn a_module_function_types_its_callers_outside() {
  let (found, outcome) = solved();
  assert_eq!(judged(&found, &outcome, "after"), "u32 -> u32");
  assert_eq!(judged(&found, &outcome, "further"), "u64 -> u64");
}

/// A module is a namespace, so its names do not shadow or join the file's.
#[test]
fn a_module_function_is_not_found_by_its_bare_name() {
  let (found, _) = solved();
  assert!(found.find("next").is_none());
}

/// The holes of a module's own store mean nothing in the file's, so an
/// unresolved definition is published as one hole and stays unresolved.
#[test]
fn an_unresolved_module_function_stays_unresolved() {
  let (found, outcome) = solved();
  let shout = found.find("open::shout").expect("the definition");
  assert!(!shout.judged(&outcome).holes().is_empty());
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
