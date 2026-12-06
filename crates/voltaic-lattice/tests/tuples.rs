//! Tuple expressions: a tuple's type is the tuple of its elements' types, and
//! a written tuple type reads element by element, so the two meet.
//!
//! Issue #139. A tuple expression used to give Lattice a fresh hole, so
//! `pair a b = (inc a, inc b)` reached `?3 -> ?4 -> ?6` and could not be
//! written. Both walks are covered: the plain one, and the wider one a
//! higher-kinded class switches on.
//!
//! Every fixture is a file under `tests/tuples/`.

use std::path::PathBuf;

use voltaic_ast::Program;
use voltaic_lattice::{Outcome, Report, solve_with, walk};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> Program {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/tuples")
    .join(format!("{name}.vlt"));
  let source = std::fs::read_to_string(&path).expect("the fixture should be readable");
  parse_source(&source).expect("the fixture should parse")
}

fn solved(name: &str) -> (Report, Outcome) {
  let found = walk(&fixture(name));
  let outcome = solve_with(&found.store, &found.known);
  (found, outcome)
}

fn judged(found: &Report, outcome: &Outcome, name: &str) -> String {
  found
    .find(name)
    .expect("the definition")
    .judged(outcome)
    .to_string()
}

#[test]
fn a_tuple_of_calls_is_the_tuple_of_their_results() {
  let (found, outcome) = solved("pair");
  assert_eq!(judged(&found, &outcome, "pair"), "u32 -> u32 -> (u32, u32)");
}

#[test]
fn a_nested_tuple_keeps_its_shape() {
  let (found, outcome) = solved("pair");
  assert_eq!(
    judged(&found, &outcome, "nested"),
    "u32 -> ((u32, bool), char)"
  );
}

#[test]
fn the_wider_walk_types_a_tuple_the_same_way() {
  let (found, outcome) = solved("pair_kinded");
  assert_eq!(judged(&found, &outcome, "pair"), "u32 -> u32 -> (u32, u32)");
  assert_eq!(
    judged(&found, &outcome, "nested"),
    "u32 -> ((u32, bool), char)"
  );
}

#[test]
fn a_written_tuple_type_meets_the_tuple_expression() {
  let (found, outcome) = solved("written");
  let contradictions = outcome.contradictions(&found.store);
  assert_eq!(contradictions.len(), 1, "{contradictions:#?}");
  let wrong = found.find("wrong").expect("the definition");
  let at = found
    .store
    .at(contradictions[0].at)
    .expect("the failing constraint")
    .provenance
    .span;
  assert!(
    wrong.span.0 <= at.0 && at.1 <= wrong.span.1,
    "the contradiction should be inside `wrong`, at {at:?}"
  );
}

/// `Span` is an alias Lattice cannot see from here, so the tuple meets it as a
/// name it may stand for: no contradiction, and the written name is kept.
#[test]
fn a_tuple_returned_as_an_unseen_alias_keeps_the_alias() {
  let (found, outcome) = solved("alias");
  assert!(outcome.contradictions(&found.store).is_empty());
  assert_eq!(judged(&found, &outcome, "widen"), "usize -> usize -> Span");
}
