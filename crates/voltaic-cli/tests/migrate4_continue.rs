//! The `continue` rewrite, #526 (doc 141 §7.1): the rest of a loop body is
//! put under the condition that lets it run, for shapes A, B and B′, and a
//! nested `continue` (shape C) is left for a hand edit.
//!
//! The emitted Rust changes (`let … else { continue }` becomes `if let`), so
//! the rewrite's gate is `Tests`, and this test holds it to behaviour: the
//! fixture and its migration are both compiled with rustc and run, and print
//! the same. `migrate4/continue/shapes.vlt.md` is the input and
//! `shapes.migrated.vlt.md` the expected text; `VOLTAIC_UPDATE=1` rewrites it
//! and then fails. The rewrite is not in the default pass yet, so the test
//! runs it by its constant.

use std::path::{Path, PathBuf};

use voltaic_driver::{CONTINUE_GUARD, migrate_text, prose_of};

mod support;

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4/continue")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

#[test]
fn the_rest_moves_under_its_guard_and_a_nested_continue_stays() {
  let path = fixture("shapes.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[CONTINUE_GUARD], no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert_eq!(outcome.applied, vec!["continue"]);
  assert_eq!(
    prose_of(&path, &outcome.text),
    prose_of(&path, &page),
    "the prose is untouched"
  );
  let expected = fixture("shapes.migrated.vlt.md");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let left: Vec<&str> = outcome
    .text
    .lines()
    .filter(|l| l.trim() == "continue" || l.trim().ends_with(" continue"))
    .collect();
  assert_eq!(left, vec!["        continue"], "only shape C's site stays");
  let again = migrate_text(&path, &outcome.text, &[CONTINUE_GUARD], no_sidecar);
  assert!(
    again.applied.is_empty(),
    "a migrated file is unchanged by a second run"
  );
}

#[test]
fn the_migrated_program_prints_what_the_original_did() {
  if support::skip_without_rustc("the_migrated_program_prints_what_the_original_did") {
    return;
  }
  prints_the_same("shapes");
}

/// Builds `<name>.vlt.md` and its migration with rustc, runs both, and
/// requires the same output.
fn prints_the_same(name: &str) {
  let before = support::transpile_path(&fixture(&format!("{name}.vlt.md"))).run();
  // rustc names the crate after the file, and `shapes.migrated` is not a name.
  let dir = std::env::temp_dir().join(format!("voltaic-continue-{name}-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  let copy = dir.join(format!("{name}_migrated.vlt.md"));
  std::fs::copy(fixture(&format!("{name}.migrated.vlt.md")), &copy)
    .expect("should copy the migration");
  let after = support::transpile_path(&copy).run();
  std::fs::remove_dir_all(&dir).ok();
  assert_eq!(before, after);
  assert!(!before.is_empty(), "the fixture prints its results");
}

fn manual_lines(outcome: &voltaic_driver::Outcome) -> Vec<usize> {
  outcome
    .manual
    .iter()
    .map(|site| {
      assert_eq!(site.0, "continue");
      assert!(site.1.reason.starts_with("manual: "), "{}", site.1.reason);
      site.1.line.expect("a site left names its line")
    })
    .collect()
}

#[test]
fn every_site_left_is_reported_as_manual_with_its_line() {
  let path = fixture("shapes.vlt.md");
  let outcome = migrate_text(&path, &read(&path), &[CONTINUE_GUARD], no_sidecar);
  let left = manual_lines(&outcome);
  assert_eq!(left.len(), 1, "shape C's one site is reported");
  let line = outcome
    .text
    .lines()
    .nth(left[0] - 1)
    .expect("the line exists");
  assert_eq!(line.trim(), "continue", "the line named is the site's");
}

/// #710: the shapes that went wrong at `voltaic-driver`'s crossing. A rest
/// whose last call is not `()` gets a `()` after it, a guard after a ladder
/// stays a statement of its own, a formatter flattening is taken whole or
/// not at all, a `continue` ending the iteration is `()`, and the site with
/// no mechanical answer is reported.
#[test]
fn the_crossings_shapes_migrate_to_the_same_program_and_report_what_is_left() {
  let path = fixture("tricky.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[CONTINUE_GUARD], no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert_eq!(outcome.applied, vec!["continue"]);
  let expected = fixture("tricky.migrated.vlt.md");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let left = manual_lines(&outcome);
  assert_eq!(left.len(), 1, "`ranked` keeps its site");
  for at in &left {
    let line = outcome.text.lines().nth(at - 1).expect("the line exists");
    assert!(
      line.trim_end().ends_with("continue"),
      "line {at} is `{line}`"
    );
  }
  let again = migrate_text(&path, &outcome.text, &[CONTINUE_GUARD], no_sidecar);
  assert!(again.applied.is_empty(), "a second run changes nothing");
  assert_eq!(manual_lines(&again), left, "and reports the same sites");
}

#[test]
fn the_crossings_shapes_print_what_they_did() {
  if support::skip_without_rustc("the_crossings_shapes_print_what_they_did") {
    return;
  }
  prints_the_same("tricky");
}

/// A `continue` nothing in its iteration follows is written `()`, at any
/// depth of rows; one with more of the iteration after it stays manual.
#[test]
fn a_continue_in_the_iterations_tail_becomes_unit() {
  let path = fixture("tail.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[CONTINUE_GUARD], no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  let expected = fixture("tail.migrated.vlt.md");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let left = manual_lines(&outcome);
  assert_eq!(left.len(), 1, "only `left` keeps its site");
}

#[test]
fn the_tail_shapes_print_what_they_did() {
  if support::skip_without_rustc("the_tail_shapes_print_what_they_did") {
    return;
  }
  prints_the_same("tail");
}
