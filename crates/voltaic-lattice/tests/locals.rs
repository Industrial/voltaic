//! Locals in the plain walk: a binding binds its name to its value's type, and
//! a `case` is walked, its arms binding their patterns and meeting the result.
//!
//! Issue #202, found by #198 and #200. Only the wider walk a higher-kinded
//! class switches on used to bind locals, so in every other file
//! `moved name = held = name; keep held` reached `?6 -> usize` and could not be
//! written, and a `case` gave a fresh hole without looking at its arms.
//!
//! Issue #204 carried the same to a `where` clause, an `if … is` condition and
//! a lambda body (`tests/locals/sites.vlt`).
//!
//! Every fixture is a file under `tests/locals/`.

use std::path::PathBuf;

use voltaic_ast::{Item, Program};
use voltaic_lattice::{Outcome, Report, solve_with, type_variables, walk};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> Program {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/locals")
    .join(format!("{name}.vlt.md"));
  let source = read_page(&path).expect("the fixture should be readable");
  parse_source(&source).expect("the fixture should parse")
}

fn solved(name: &str) -> (Report, Outcome) {
  let found = walk(&fixture(name));
  assert!(
    found.known.kinded.is_empty(),
    "these fixtures must exercise the plain walk, so none declares a higher-kinded class"
  );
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
fn a_type_flows_through_a_plain_binding() {
  let (found, outcome) = solved("plain");
  assert_eq!(judged(&found, &outcome, "moved"), "&str -> usize");
  assert_eq!(judged(&found, &outcome, "chained"), "&str -> usize");
}

#[test]
fn a_shadowing_binding_takes_its_value_type_and_an_ascription_pins_it() {
  let (found, outcome) = solved("plain");
  assert_eq!(judged(&found, &outcome, "shadowed"), "&str -> usize");
  assert_eq!(judged(&found, &outcome, "ascribed"), "&str -> &str");
}

#[test]
fn a_case_is_walked_and_its_arms_meet_the_result() {
  let (found, outcome) = solved("plain");
  assert_eq!(judged(&found, &outcome, "shorter"), "&str -> usize");
}

#[test]
fn a_case_arm_binds_its_pattern_to_the_scrutinee() {
  let (found, outcome) = solved("plain");
  assert_eq!(judged(&found, &outcome, "bound"), "&str -> usize");
}

/// #200's tuple patterns and fields, which used to be typed only in the wider
/// walk: a bound tuple's field, a tuple binding, and a tuple `case` arm.
#[test]
fn a_tuple_flows_through_a_binding_and_a_case_arm() {
  let (found, outcome) = solved("plain");
  assert_eq!(judged(&found, &outcome, "through"), "u32 -> u32");
  assert_eq!(judged(&found, &outcome, "split"), "u32 -> bool");
  assert_eq!(judged(&found, &outcome, "cased"), "u32 -> bool");
}

#[test]
fn a_binding_inside_a_nested_block_is_in_scope_there() {
  let (found, outcome) = solved("plain");
  assert_eq!(judged(&found, &outcome, "scoped"), "&str -> usize");
  let contradictions = outcome.contradictions(&found.store);
  assert!(contradictions.is_empty(), "{contradictions:#?}");
}

/// A `given` clause's type parameters are a scheme too, or a binding's value
/// now walked meets them as rigid names: `wide : u64 = widen n` was a false
/// `U` against `u64` in `examples/binder.vlt.md` once bindings were walked.
#[test]
fn a_given_clause_is_instantiated_per_use() {
  let (found, outcome) = solved("given");
  let contradictions = outcome.contradictions(&found.store);
  assert!(contradictions.is_empty(), "{contradictions:#?}");
  assert_eq!(judged(&found, &outcome, "direct"), "u32 -> u64");
  assert_eq!(judged(&found, &outcome, "held"), "u32 -> u64");
}

/// #204: a `where` clause's bindings are in scope for the body, in order, and
/// bind through #201's pattern binder.
#[test]
fn a_where_binding_is_in_scope_for_the_body() {
  let (found, outcome) = solved("sites");
  assert_eq!(judged(&found, &outcome, "whered"), "&str -> usize");
  assert_eq!(judged(&found, &outcome, "whered_chain"), "&str -> usize");
  assert_eq!(judged(&found, &outcome, "whered_tuple"), "u32 -> bool");
}

/// #204: an `if … is` condition binds its pattern to the tested value, and the
/// names it binds are in scope in the `then` block.
#[test]
fn an_if_is_condition_binds_its_pattern_in_the_then_block() {
  let (found, outcome) = solved("sites");
  assert_eq!(judged(&found, &outcome, "tested"), "&str -> usize");
  assert_eq!(judged(&found, &outcome, "tested_literal"), "u32 -> u32");
  assert_eq!(judged(&found, &outcome, "tested_tuple"), "u32 -> bool");
}

/// #204: a lambda's body is walked with its parameters bound, so one parameter
/// is one type across its uses, and a binding inside the body binds.
#[test]
fn a_lambda_body_is_walked_with_its_parameters_bound() {
  let (found, outcome) = solved("sites");
  assert_eq!(judged(&found, &outcome, "lambda_shared"), "&str -> &str");
  assert_eq!(judged(&found, &outcome, "lambda_bound"), "&str -> &str");
  let contradictions = outcome.contradictions(&found.store);
  assert!(contradictions.is_empty(), "{contradictions:#?}");
}

#[test]
fn a_given_clause_names_its_type_parameters_and_nothing_else() {
  let program = fixture("given");
  let variables = |name: &str| {
    program
      .items
      .iter()
      .find_map(|item| match item {
        Item::Fn(f) if f.name.text == name => Some(type_variables(&f.sig)),
        _ => None,
      })
      .expect("the definition")
  };
  assert_eq!(variables("widen"), vec!["U", "T"]);
  assert_eq!(
    variables("measured"),
    vec!["F"],
    "a lifetime, a const parameter, and the commas and `->` inside a bound are not type parameters"
  );
  assert!(variables("direct").is_empty());
}

/// #207: a guarded clause's pattern row binds its pattern for the row's body,
/// as `if … is` and a guard ladder already did.
#[test]
fn a_guarded_clause_binds_its_pattern_row() {
  let (found, outcome) = solved("patterns");
  assert_eq!(judged(&found, &outcome, "guarded"), "u32 -> u32");
}

/// #207: a constructor of a `data` type declared in the file binds each
/// payload to its field type, instantiated per use.
#[test]
fn a_declared_constructor_binds_its_payload() {
  let (found, outcome) = solved("patterns");
  assert_eq!(judged(&found, &outcome, "sides"), "u32 -> u32");
  assert_eq!(judged(&found, &outcome, "radius"), "u32 -> f64");
  assert_eq!(judged(&found, &outcome, "untagged"), "u32 -> bool");
  let contradictions = outcome.contradictions(&found.store);
  assert!(contradictions.is_empty(), "{contradictions:#?}");
}

/// #207: `Some`, `Ok` and `Err` bind their payload once the scrutinee is known
/// to be an `Option` or a `Result`, in a file with no higher-kinded class.
#[test]
fn an_option_or_result_pattern_binds_its_payload_once_the_scrutinee_is_known() {
  let (found, outcome) = solved("patterns");
  assert_eq!(judged(&found, &outcome, "opened"), "u32 -> u32");
  assert_eq!(judged(&found, &outcome, "unwrapped"), "u32 -> u32");
  assert_eq!(judged(&found, &outcome, "errored"), "u32 -> bool");
  assert_eq!(judged(&found, &outcome, "guarded_some"), "u32 -> u32");
}

/// #207: a `Some` pattern on a scrutinee nothing has typed does not make it an
/// `Option`, so #93's rule that only a higher-kinded file types the prelude
/// constructors still holds.
#[test]
fn a_constructor_pattern_does_not_type_an_unknown_scrutinee() {
  let (found, outcome) = solved("patterns");
  let unknown = judged(&found, &outcome, "unknown");
  assert!(unknown.starts_with('?'), "{unknown}");
}

/// #212: a payload matched through a single reference is bound by reference,
/// as rustc's match ergonomics bind it. #207 left it a hole, because the
/// arithmetic rule would then have typed `3.0 * r` as `&f64`.
#[test]
fn a_payload_through_a_reference_binds_by_reference() {
  let (found, outcome) = solved("patterns");
  assert_eq!(judged(&found, &outcome, "borrowed"), "&Shape -> &f64");
  let (found, outcome) = solved("references");
  assert_eq!(judged(&found, &outcome, "width"), "&Shape -> &f64");
  assert_eq!(judged(&found, &outcome, "sides"), "&Shape -> u32");
  let contradictions = outcome.contradictions(&found.store);
  assert!(contradictions.is_empty(), "{contradictions:#?}");
}

/// #212: arithmetic on a primitive number reads a reference operand through,
/// and gives the owned number, as std's `T op &T`, `&T op T` and `&T op &T`
/// impls do. On `main` each of these took the left operand's type, `&f64`.
#[test]
fn arithmetic_on_a_referenced_number_gives_the_owned_number() {
  let (found, outcome) = solved("references");
  assert_eq!(judged(&found, &outcome, "scaled"), "u32 -> f64");
  assert_eq!(judged(&found, &outcome, "squared"), "u32 -> f64");
  assert_eq!(judged(&found, &outcome, "shifted"), "u32 -> f64");
  assert_eq!(judged(&found, &outcome, "bumped"), "u32 -> usize");
  assert_eq!(judged(&found, &outcome, "area"), "&Shape -> f64");
}

/// #212: a type that is not a primitive number keeps the old rule, and two
/// unknown operands still meet, so nothing inferred before is lost.
#[test]
fn arithmetic_on_anything_else_keeps_the_shared_type() {
  let (found, outcome) = solved("references");
  assert_eq!(judged(&found, &outcome, "combined"), "u32 -> &Meters");
  let owned = judged(&found, &outcome, "owned");
  let (from, to) = owned.split_once(" -> ").expect("an arrow");
  assert!(from.starts_with('?') && from == to, "{owned}");
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
