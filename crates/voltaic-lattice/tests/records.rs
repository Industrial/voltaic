//! Record literals: a record of a `data` type declared in the file has that
//! type, its generic parameters instantiated afresh per literal, and each
//! field's value meets the field's declared type.
//!
//! Issue #216, found by #214. A record literal gave a fresh hole and, outside
//! a file with a higher-kinded class, its fields were never walked, so
//! `wrap label = Named { label }` inferred `?0 -> ?2`. The constructor table
//! is #207's `variant.vlt`, which now carries record constructors too.
//!
//! Every fixture is a file under `tests/records/`.

use std::path::PathBuf;

use voltaic_ast::Program;
use voltaic_lattice::{Outcome, Report, solve_with, walk};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> Program {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/records")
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

fn plain() -> (Report, Outcome) {
  let (found, outcome) = solved("literals");
  assert!(
    found.known.kinded.is_empty(),
    "`literals` must exercise the plain walk, so it declares no higher-kinded class"
  );
  (found, outcome)
}

#[test]
fn a_record_literal_has_its_declared_type_and_types_a_punned_field() {
  let (found, outcome) = plain();
  assert_eq!(judged(&found, &outcome, "punned"), "String -> Named");
  assert_eq!(judged(&found, &outcome, "written"), "String -> Named");
  let contradictions = outcome.contradictions(&found.store);
  assert!(contradictions.is_empty(), "{contradictions:#?}");
}

/// An instance method's ascription names `Self`, and the literal names the
/// type: the walk reads `Self` as the owner, or `examples/receiver.vlt.md`'s
/// `start : u32 -> Self` would be a false `VLT1004`.
#[test]
fn a_record_literal_meets_self_in_an_instance_method() {
  let (found, outcome) = plain();
  assert_eq!(judged(&found, &outcome, "fresh"), "String -> Named");
  let contradictions = outcome.contradictions(&found.store);
  assert!(contradictions.is_empty(), "{contradictions:#?}");
}

#[test]
fn a_generic_record_is_instantiated_per_literal() {
  let (found, outcome) = plain();
  assert_eq!(judged(&found, &outcome, "paired"), "bool -> Pair<bool>");
  assert_eq!(
    judged(&found, &outcome, "apart"),
    "bool -> &str -> (Pair<bool>, Pair<&str>)"
  );
}

#[test]
fn a_record_variant_has_its_enum_type_bare_or_qualified() {
  let (found, outcome) = plain();
  assert_eq!(judged(&found, &outcome, "circle"), "f64 -> Shape");
  assert_eq!(judged(&found, &outcome, "qualified"), "f64 -> Shape");
}

#[test]
fn a_nested_record_and_a_spread_meet_their_declared_types() {
  let (found, outcome) = plain();
  assert_eq!(judged(&found, &outcome, "nested"), "String -> Outer");
  assert_eq!(judged(&found, &outcome, "respread"), "Outer -> Outer");
}

/// `base { size = 4 }` lowers to a block that moves `base`, writes the field
/// and gives `base` back, so the update has the base's type.
#[test]
fn a_record_update_has_its_base_type() {
  let (found, outcome) = plain();
  assert_eq!(judged(&found, &outcome, "rebuilt"), "String -> Outer");
  let updated = judged(&found, &outcome, "updated");
  let (from, to) = updated.split_once(" -> ").expect("an arrow");
  assert!(from.starts_with('?') && from == to, "{updated}");
}

#[test]
fn a_record_of_a_type_not_declared_in_the_file_stays_unknown() {
  let (found, outcome) = plain();
  let foreign = judged(&found, &outcome, "foreign");
  let (from, to) = foreign.split_once(" -> ").expect("an arrow");
  assert!(
    from.starts_with('?') && to.starts_with('?') && from != to,
    "{foreign}"
  );
}

#[test]
fn a_field_value_contradicting_its_declared_type_is_reported() {
  let (found, outcome) = solved("mismatch");
  let contradictions = outcome.contradictions(&found.store);
  assert_eq!(contradictions.len(), 1, "{contradictions:#?}");
}

#[test]
fn the_wider_walk_types_a_record_literal_the_same_way() {
  let (found, outcome) = solved("deep");
  assert!(
    !found.known.kinded.is_empty(),
    "`deep` must exercise the wider walk, so it declares a higher-kinded class"
  );
  assert_eq!(judged(&found, &outcome, "punned"), "String -> Named");
  assert_eq!(judged(&found, &outcome, "paired"), "bool -> Pair<bool>");
  let updated = judged(&found, &outcome, "updated");
  let (from, to) = updated.split_once(" -> ").expect("an arrow");
  assert!(from.starts_with('?') && from == to, "{updated}");
  let foreign = judged(&found, &outcome, "foreign");
  let (from, to) = foreign.split_once(" -> ").expect("an arrow");
  assert!(
    from.starts_with('?') && to.starts_with('?') && from != to,
    "{foreign}"
  );
}

/// Issue #619. A field's declared type names the record's parameters, and a
/// read is at the record's arguments: `inner` on a `Boxed<bool>` is `bool`,
/// where it used to be the declaration's own `T`. A `fn(T) -> T` field reads
/// as the arrow it is called as (#525), so `apply_of` is curried.
#[test]
fn a_generic_records_field_is_read_at_the_records_arguments() {
  let (found, outcome) = solved("generic_field");
  assert_eq!(judged(&found, &outcome, "inner_of"), "bool -> bool");
  assert_eq!(judged(&found, &outcome, "items_of"), "bool -> Vec<bool>");
  assert_eq!(judged(&found, &outcome, "apply_of"), "bool -> bool -> bool");
  assert_eq!(judged(&found, &outcome, "second_of"), "u8 -> char");
  assert!(outcome.failures.is_empty(), "{:#?}", outcome.failures);
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
