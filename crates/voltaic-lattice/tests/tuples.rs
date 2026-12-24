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
use voltaic_lattice::{Obligation, Outcome, Reason, Report, Store, Ty, solve, solve_with, walk};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> Program {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/tuples")
    .join(format!("{name}.vlt.md"));
  let source = read_page(&path).expect("the fixture should be readable");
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

/// Issue #200. `p.N` on a tuple is its N-th element, in the plain walk, and
/// through a nested tuple and into a call.
#[test]
fn a_tuple_field_is_the_element_at_its_index() {
  let (found, outcome) = solved("fields");
  assert_eq!(judged(&found, &outcome, "first"), "u32 -> u32");
  assert_eq!(judged(&found, &outcome, "second"), "u32 -> bool");
  assert_eq!(judged(&found, &outcome, "inner"), "u32 -> bool");
  assert_eq!(judged(&found, &outcome, "counted"), "u32 -> u32");
}

/// An index past the end is rustc's to report: Lattice adds no check, so the
/// result stays a hole and nothing is a contradiction.
#[test]
fn a_tuple_field_out_of_range_is_left_to_rustc() {
  let (found, outcome) = solved("fields");
  assert!(outcome.contradictions(&found.store).is_empty());
  let beyond = judged(&found, &outcome, "beyond");
  assert!(beyond.starts_with("u32 -> ?"), "{beyond}");
}

/// The wider walk binds locals, so a field of a bound tuple is typed too.
#[test]
fn the_wider_walk_types_a_tuple_field_the_same_way() {
  let (found, outcome) = solved("fields_kinded");
  assert_eq!(judged(&found, &outcome, "second"), "u32 -> bool");
  assert_eq!(judged(&found, &outcome, "through"), "u32 -> bool");
}

/// A tuple pattern binds each name to its element: in a binding, in a `case`
/// arm, nested, and under `name@`.
#[test]
fn a_tuple_pattern_binds_each_name_to_its_element() {
  let (found, outcome) = solved("patterns");
  assert!(outcome.contradictions(&found.store).is_empty());
  assert_eq!(judged(&found, &outcome, "destructure"), "u32 -> bool");
  assert_eq!(judged(&found, &outcome, "cased"), "u32 -> bool");
  assert_eq!(judged(&found, &outcome, "deep"), "u32 -> (u32, char)");
  assert_eq!(
    judged(&found, &outcome, "named"),
    "u32 -> ((u32, bool), u32)"
  );
}

/// A pattern with `..` in it does not say which element each name is, so its
/// names keep the holes they had before.
#[test]
fn a_tuple_pattern_with_a_rest_is_not_guessed_at() {
  let (found, outcome) = solved("patterns");
  let rest = judged(&found, &outcome, "rest");
  assert!(rest.starts_with("u32 -> ?"), "{rest}");
}

/// The element a pattern binds meets a written signature like any other type.
#[test]
fn a_pattern_bound_element_meets_the_written_signature() {
  let (found, outcome) = solved("pattern_written");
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

/// #161's rule still holds for a pattern: a tuple pattern against a name
/// Lattice cannot see through is no mismatch, and its names stay holes.
#[test]
fn a_tuple_pattern_against_an_unseen_alias_is_not_a_mismatch() {
  let (found, outcome) = solved("alias_pattern");
  assert!(outcome.contradictions(&found.store).is_empty());
  let left = judged(&found, &outcome, "left");
  assert!(left.starts_with("usize -> usize -> ?"), "{left}");
}

/// A field read through a reference auto-derefs to the element itself, as
/// rustc does; a pattern matched through one binds a reference to it, as
/// match ergonomics does.
#[test]
fn a_reference_to_a_tuple_reads_and_binds_as_rust_does() {
  let pair = Ty::tuple(vec![Ty::named("u32"), Ty::named("bool")]);
  let borrowed = Ty::applied("&", vec![pair]);
  let mut store = Store::new();
  let read = store.fresh_hole();
  let bound = store.fresh_hole();
  store.require(
    Obligation::Member {
      recv: borrowed.clone(),
      name: "1".to_string(),
      args: Vec::new(),
      result: read.clone(),
    },
    (0, 3),
    Reason::FieldAccess,
  );
  store.require(
    Obligation::Member {
      recv: borrowed,
      name: "0".to_string(),
      args: Vec::new(),
      result: bound.clone(),
    },
    (4, 7),
    Reason::ElementOf,
  );
  let outcome = solve(&store);
  assert!(outcome.is_solved());
  assert_eq!(outcome.resolved(&read).to_string(), "bool");
  assert_eq!(outcome.resolved(&bound).to_string(), "&u32");
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
