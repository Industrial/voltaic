//! The Lean model `voltaic lean` emits for each fixture, compared as exact text.
//!
//! Industrial/voltaic#65. Every fixture is a file under `tests/model/` with its
//! expected `.lean` beside it. `VOLTAIC_UPDATE=1` rewrites the expectations and
//! then fails, so a changed expectation is always reviewed.
//!
//! This test compares text. It does not run Lean: whether Lean *accepts* these
//! models, and the theorems in `proofs/`, is `scripts/lean-check.sh`, which
//! needs a Lean toolchain the ordinary gate does not have.

use std::path::PathBuf;

use voltaic_lean::{Model, model};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/model")
    .join(name)
}

fn modelled(name: &str, namespace: &str) -> Model {
  let path = fixture(&format!("{name}.vlt"));
  let source = std::fs::read_to_string(&path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
  let program = parse_source(&source).expect("the fixture should parse");
  model(&program, namespace)
}

fn matches_expectation(name: &str, namespace: &str) -> Model {
  let actual = modelled(name, namespace);
  let expected_path = fixture(&format!("{name}.lean"));
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected_path, &actual.text).expect("should write the expectation");
    panic!(
      "rewrote {} — review the diff rather than absorbing it",
      expected_path.display()
    );
  }
  let expected = std::fs::read_to_string(&expected_path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", expected_path.display()));
  assert_eq!(actual.text, expected, "{name}.vlt's Lean model changed");
  actual
}

#[test]
fn shapes_models_every_kind_of_declaration() {
  let result = matches_expectation("shapes", "Shapes");
  assert_eq!(result.skipped(), 0, "{:#?}", result.outcomes);
}

#[test]
fn arithmetic_puts_overflow_in_the_model() {
  let result = matches_expectation("arithmetic", "Arithmetic");
  assert_eq!(result.skipped(), 0, "{:#?}", result.outcomes);
}

#[test]
fn lookup_models_the_question_mark_on_option() {
  let result = matches_expectation("lookup", "Lookup");
  assert_eq!(result.skipped(), 0, "{:#?}", result.outcomes);
}

#[test]
fn words_models_a_case_over_string_literals() {
  let result = matches_expectation("words", "Words");
  assert_eq!(result.skipped(), 0, "{:#?}", result.outcomes);
}

#[test]
fn equations_model_a_function_of_several_clauses_as_one_match() {
  let result = matches_expectation("equations", "Equations");
  assert_eq!(result.skipped(), 0, "{:#?}", result.outcomes);
}

#[test]
fn declined_names_a_reason_for_everything_it_leaves_out() {
  let result = matches_expectation("declined", "Declined");
  assert_eq!(result.modelled(), 3, "{:#?}", result.outcomes);
  assert_eq!(result.skipped(), 6, "{:#?}", result.outcomes);
  for outcome in &result.outcomes {
    if let Some(reason) = &outcome.reason {
      assert!(
        !reason.is_empty(),
        "{} was left out with no reason",
        outcome.name
      );
      assert!(
        result.text.contains(reason.as_str()),
        "the reason for {} is missing from the emitted file",
        outcome.name
      );
    }
  }
}

/// A function that calls an unmodelled one is itself left out, and says which
/// call stopped it. Without this a model could silently refer to a name Lean
/// has never seen.
#[test]
fn a_caller_of_an_unmodelled_function_is_left_out_too() {
  let result = modelled("declined", "Declined");
  let through = result
    .outcomes
    .iter()
    .find(|o| o.name == "through_sum")
    .expect("through_sum is a candidate");
  assert!(through.reason.is_some(), "{through:#?}");
  assert!(!result.text.contains("def through_sum"), "{}", result.text);
}

/// A function that can panic is emitted in `Voltaic.Run`, and one that cannot
/// is not: the return type is how a reader, and a theorem, tells them apart.
#[test]
fn only_a_function_that_can_panic_returns_a_run() {
  let result = modelled("arithmetic", "Arithmetic");
  let line = |name: &str| {
    result
      .text
      .lines()
      .find(|l| l.starts_with(&format!("def {name} ")))
      .unwrap_or_else(|| panic!("{name} should be modelled:\n{}", result.text))
      .to_string()
  };
  assert!(
    line("Counter.next").contains("Voltaic.Run"),
    "{}",
    line("Counter.next")
  );
  assert!(
    !line("Counter.behind").contains("Voltaic.Run"),
    "{}",
    line("Counter.behind")
  );
  assert!(
    !line("within").contains("Voltaic.Run"),
    "{}",
    line("within")
  );
}

/// The prelude ships inside the crate, so `voltaic lean --prelude` needs no
/// file beside the binary.
#[test]
fn the_prelude_is_embedded() {
  assert!(voltaic_lean::PRELUDE.contains("namespace Voltaic"));
  assert!(voltaic_lean::PRELUDE.contains("def saturating_add"));
}
