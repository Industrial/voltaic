//! Industrial/voltaic#674: three defects in the Rust a literate page emits.

mod support;

use std::path::PathBuf;

fn fixture(name: &str) -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/literate_emit")
    .join(name)
}

fn emitted(name: &str) -> String {
  support::transpile_path(&fixture(name)).rust.clone()
}

/// An erased item leaves no blank line behind, so the output is rustfmt-clean.
#[test]
fn an_item_that_emits_no_rust_leaves_no_blank_line() {
  if !support::rustfmt_available() {
    return;
  }
  let rust = emitted("literate_no_rust_items.vlt.md");
  assert!(
    !rust.contains("\n\n\n"),
    "two blank lines in a row:\n{rust}"
  );
  assert_eq!(rust, support::rustfmt(&rust), "rustfmt would reformat it");
}

/// The prose above a receiver equation is one doc comment, not two.
#[test]
fn prose_above_a_receiver_equation_is_written_once() {
  let rust = emitted("literate_receiver_prose.vlt.md");
  let prose = "The area of a square is the square of its side.";
  assert_eq!(rust.matches(prose).count(), 1, "doubled prose:\n{rust}");
}

/// A bare carriage return in prose never reaches a doc comment.
#[test]
fn a_bare_carriage_return_does_not_reach_a_doc_comment() {
  let rust = emitted("literate_bare_cr.vlt.md");
  assert!(!rust.contains('\r'), "a CR reached the Rust:\n{rust:?}");
  assert!(rust.contains("bare carriage return in it"));
}

/// Each fixture still builds, compiles warning-free and prints what it should.
#[test]
fn every_fixture_runs_and_prints_its_expectation() {
  if support::skip_without_rustc("every_fixture_runs_and_prints_its_expectation") {
    return;
  }
  for name in [
    "literate_no_rust_items",
    "literate_receiver_prose",
    "literate_bare_cr",
  ] {
    let source = fixture(&format!("{name}.vlt.md"));
    let expected = std::fs::read_to_string(source.with_file_name(format!("{name}.stdout")))
      .expect("should read the expectation");
    assert_eq!(support::transpile_path(&source).run(), expected, "{name}");
  }
}
