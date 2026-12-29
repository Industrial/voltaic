//! A definition's written result is the type it publishes (#768).
//!
//! When the body's type and the written result do not unify, the gap is one
//! rustc may close — a deref coercion, here — or a real mistake, and either
//! way rustc judges the program against the written type, so that is the type
//! Lattice publishes. It used to publish the body's type instead. When the two
//! unify, the published spelling is the solved one, unchanged.
//!
//! Every fixture is a file under `tests/written_result/`.

use std::path::PathBuf;

use voltaic_ast::Program;
use voltaic_lattice::{Outcome, Report, solve_with, walk};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> Program {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/written_result")
    .join(format!("{name}.vlt.md"));
  let source = read_page(&path).expect("the fixture should be readable");
  parse_source(&source).expect("the fixture should parse")
}

fn solved(name: &str) -> (Report, Outcome) {
  let found = walk(&fixture(name));
  let outcome = solve_with(&found.store, &found.known);
  (found, outcome)
}

#[test]
fn a_result_the_body_does_not_unify_with_is_published_as_written() {
  let (found, outcome) = solved("coerced");
  let label = found.find("label").expect("the definition");
  assert_eq!(label.stated(&outcome).to_string(), "&Tag -> &str");
}

/// A diagnostic quotes what the body was inferred to be, which is not what is
/// published.
#[test]
fn the_judged_type_is_still_the_bodys() {
  let (found, outcome) = solved("coerced");
  let label = found.find("label").expect("the definition");
  assert_eq!(label.judged(&outcome).to_string(), "&Tag -> &String");
}

#[test]
fn a_result_the_body_unifies_with_keeps_its_solved_spelling() {
  let (found, outcome) = solved("aliased");
  let deepest = found.find("deepest").expect("the definition");
  assert_eq!(deepest.stated(&outcome).to_string(), "u32 -> f64");
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
