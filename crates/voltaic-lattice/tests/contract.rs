//! Refinements at the boundary (Industrial/voltaic#52, doc 95 §10.13).
//!
//! A `data` with one unnamed field may carry a predicate about that field,
//! `where it.0 >= 1`, and must then name the function that checks a value at
//! run time, `@voltaic::refine check = Port::parse`. `checked_types` reads both
//! and refuses every other shape; `hypotheses_checked` grants the predicate on
//! the `Some` / `Ok` branch of a call to that function; `schema_of` maps the
//! single-variable bounds to JSON Schema keywords and lists the rest as
//! unmapped.
//!
//! Every fixture is a file under `tests/contract/`.

use std::path::PathBuf;

use voltaic_ast::{FnDecl, Item, Program};
use voltaic_lattice::{
  Checked, Comparison, Predicate, SUBJECT, Term, checked_types, hypotheses, hypotheses_checked,
  schema_of,
};
mod support;

use support::parse_source;

fn fixture(name: &str) -> (String, Program) {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/contract")
    .join(format!("{name}.vlt.md"));
  let source = read_page(&path).expect("the fixture should be readable");
  let program = parse_source(&source).expect("the fixture should parse");
  (source, program)
}

fn function<'a>(program: &'a Program, name: &str) -> &'a FnDecl {
  program
    .items
    .iter()
    .find_map(|item| match item {
      Item::Fn(f) if f.name.text == name => Some(f),
      _ => None,
    })
    .unwrap_or_else(|| panic!("the fixture declares `{name}`"))
}

fn only_check(program: &Program) -> Checked {
  let found = checked_types(program);
  assert_eq!(found.len(), 1, "one refined type");
  found
    .into_iter()
    .next()
    .expect("one")
    .unwrap_or_else(|p| panic!("should be accepted: {}", p.message))
}

fn refused(name: &str) -> (String, bool) {
  let (_, program) = fixture(name);
  let found = checked_types(&program);
  assert_eq!(found.len(), 1, "{name}: one refined type");
  match found.into_iter().next().expect("one") {
    Ok(_) => panic!("{name} should be refused"),
    Err(problem) => (problem.message, problem.fragment),
  }
}

fn rendered(held: &[Predicate]) -> Vec<String> {
  held.iter().map(ToString::to_string).collect()
}

#[test]
fn a_refined_type_names_its_check_and_its_predicate() {
  let (_, program) = fixture("checked");
  let checked = only_check(&program);
  assert_eq!(checked.type_name, "Port");
  assert_eq!(checked.constructor, "Port");
  assert_eq!(checked.check, "Port::parse");
  assert_eq!(checked.predicate.to_string(), "it.0 >= 1 and it.0 <= 49151");
}

#[test]
fn the_constructor_demands_the_predicate_of_its_argument() {
  let (_, program) = fixture("checked");
  let checked = only_check(&program);
  assert_eq!(checked.demanded("n").to_string(), "n >= 1 and n <= 49151");
}

#[test]
fn the_some_branch_of_the_check_holds_the_predicate() {
  let (source, program) = fixture("checked");
  let checks = vec![only_check(&program)];
  let serve = function(&program, "serve");
  let inside = source.find("probe port").expect("a probe");
  assert_eq!(
    rendered(&hypotheses_checked(serve, inside, &checks)),
    ["port.0 >= 1", "port.0 <= 49151"]
  );
  let after = source.find("report other").expect("a report");
  assert_eq!(
    rendered(&hypotheses_checked(serve, after, &checks)),
    ["other.0 >= 1", "other.0 <= 49151"]
  );
}

#[test]
fn a_guarded_clause_row_holds_the_predicate() {
  let (source, program) = fixture("guarded");
  let checks = vec![only_check(&program)];
  let serve = function(&program, "serve");
  let inside = source.find("probe port").expect("a probe");
  assert_eq!(
    rendered(&hypotheses_checked(serve, inside, &checks)),
    ["port.0 >= 1"]
  );
}

#[test]
fn without_the_check_nothing_is_granted() {
  let (source, program) = fixture("checked");
  let serve = function(&program, "serve");
  let inside = source.find("probe port").expect("a probe");
  assert!(hypotheses(serve, inside).is_empty());
}

#[test]
fn every_other_shape_is_refused() {
  for (name, wanted, fragment) in [
    ("no_check", "names no checking constructor", false),
    ("no_predicate", "states no predicate", false),
    (
      "wrong_return",
      "must return `Option Port` or `Result Port _`",
      false,
    ),
    ("missing_check", "is not a function in this file", false),
    ("two_fields", "one constructor and one unnamed field", false),
    ("stray_name", "may mention only its field", true),
    ("product", "outside the decidable fragment", true),
  ] {
    let (message, outside) = refused(name);
    assert!(message.contains(wanted), "{name}: {message}");
    assert_eq!(outside, fragment, "{name}: {message}");
  }
}

#[test]
fn a_type_without_a_refinement_is_not_read() {
  let (_, program) = fixture("plain");
  assert!(checked_types(&program).is_empty());
}

fn subject() -> Term {
  Term::variable(SUBJECT)
}

fn bound(op: Comparison, k: i64) -> Predicate {
  Predicate::compare(subject(), op, Term::literal(k))
}

#[test]
fn single_variable_bounds_are_json_schema_keywords() {
  let range = Predicate::All(vec![
    bound(Comparison::AtLeast, 1),
    bound(Comparison::AtMost, 49151),
  ]);
  let schema = schema_of(&range, SUBJECT);
  assert_eq!(
    schema.keywords,
    [("minimum".to_string(), 1), ("maximum".to_string(), 49151)]
  );
  assert!(schema.unmapped.is_empty());

  let strict = Predicate::All(vec![
    bound(Comparison::Above, 0),
    bound(Comparison::Below, 10),
  ]);
  assert_eq!(
    schema_of(&strict, SUBJECT).keywords,
    [
      ("exclusiveMinimum".to_string(), 0),
      ("exclusiveMaximum".to_string(), 10)
    ]
  );
}

#[test]
fn a_bound_written_the_other_way_round_reads_the_same() {
  let flipped = Predicate::compare(Term::literal(1), Comparison::AtMost, subject());
  assert_eq!(
    schema_of(&flipped, SUBJECT).keywords,
    [("minimum".to_string(), 1)]
  );
}

#[test]
fn a_length_bound_is_a_length_keyword() {
  let short = Predicate::compare(
    Term::length_of(SUBJECT),
    Comparison::Below,
    Term::literal(9),
  );
  assert_eq!(
    schema_of(&short, SUBJECT).keywords,
    [("maxLength".to_string(), 8)]
  );
}

#[test]
fn anything_else_is_listed_as_unmapped() {
  let scaled = Predicate::compare(subject().scaled(2), Comparison::Below, Term::literal(10));
  let either = Predicate::Any(vec![
    bound(Comparison::Same, 0),
    bound(Comparison::AtLeast, 1024),
  ]);
  let other = Predicate::compare(subject(), Comparison::Below, Term::variable("limit"));
  for p in [scaled, either, other] {
    let schema = schema_of(&p, SUBJECT);
    assert!(schema.keywords.is_empty(), "{p}");
    assert_eq!(schema.unmapped, [p.to_string()]);
  }
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
