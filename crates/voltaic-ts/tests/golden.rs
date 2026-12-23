//! The TypeScript `voltaic ts` prints for each fixture, compared as exact text.
//!
//! Industrial/voltaic#56. Every fixture is a file under `tests/golden/` with its
//! expected `.ts` beside it. `VOLTAIC_UPDATE=1` rewrites the expectations and
//! then fails, so a changed expectation is always reviewed.
//!
//! This test compares text. Whether `tsc --strict` *accepts* the expectations
//! is `scripts/ts-check.sh`, which needs a TypeScript toolchain.

use std::path::PathBuf;

use voltaic_parser::parse_source;
use voltaic_ts::{Printed, print};

fn fixture(name: &str) -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/golden")
    .join(name)
}

fn matches_expectation(name: &str) -> Printed {
  let path = fixture(&format!("{name}.vlt.md"));
  let text = std::fs::read_to_string(&path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
  let source = code_of(&text);
  let program = parse_source(&source).expect("the fixture should parse");
  let actual = print(&program);
  let expected_path = fixture(&format!("{name}.ts"));
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected_path, &actual.text).expect("should write the expectation");
    panic!(
      "rewrote {} — review the diff rather than absorbing it",
      expected_path.display()
    );
  }
  let expected = std::fs::read_to_string(&expected_path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", expected_path.display()));
  assert_eq!(actual.text, expected, "{name}.vlt.md's TypeScript changed");
  actual
}

#[test]
fn shapes_prints_every_kind_of_declaration() {
  let result = matches_expectation("shapes");
  assert_eq!(result.skipped(), 0, "{:#?}", result.outcomes);
}

#[test]
fn generics_prints_a_guard_that_takes_a_guard_per_parameter() {
  let result = matches_expectation("generics");
  assert_eq!(result.skipped(), 0, "{:#?}", result.outcomes);
}

#[test]
fn contract_prints_everything_the_round_trip_carries() {
  let result = matches_expectation("contract");
  assert_eq!(result.skipped(), 0, "{:#?}", result.outcomes);
}

#[test]
fn declined_names_a_reason_for_everything_it_leaves_out() {
  let result = matches_expectation("declined");
  let printed: Vec<&str> = result
    .outcomes
    .iter()
    .filter(|o| o.reason.is_none())
    .map(|o| o.name.as_str())
    .collect();
  assert_eq!(printed, ["Pair", "Kept"], "{:#?}", result.outcomes);
}

#[test]
fn a_type_that_names_a_skipped_type_is_skipped_with_it() {
  let result = matches_expectation("declined");
  let holder = result
    .outcomes
    .iter()
    .find(|o| o.name == "Holder")
    .expect("Holder is a candidate");
  assert_eq!(
    holder.reason.as_deref(),
    Some("type `Handle` is not printed")
  );
}

#[test]
fn every_output_carries_the_guard_prelude() {
  let result = matches_expectation("declined");
  assert!(result.text.contains(voltaic_ts::PRELUDE));
}

/// The code of a page: its `voltaic` blocks, every other line blank so line
/// numbers stay those of the page.
fn code_of(page: &str) -> String {
  let mut inside = false;
  page
    .lines()
    .map(|line| {
      if line.starts_with("```voltaic") {
        inside = true;
        ""
      } else if inside && line.starts_with("```") {
        inside = false;
        ""
      } else if inside {
        line
      } else {
        ""
      }
    })
    .collect::<Vec<_>>()
    .join("\n")
}
