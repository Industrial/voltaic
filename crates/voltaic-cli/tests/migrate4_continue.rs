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
  let before = support::transpile_path(&fixture("shapes.vlt.md")).run();
  // rustc names the crate after the file, and `shapes.migrated` is not a name.
  let dir = std::env::temp_dir().join(format!("voltaic-continue-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  let copy = dir.join("shapes_migrated.vlt.md");
  std::fs::copy(fixture("shapes.migrated.vlt.md"), &copy).expect("should copy the migration");
  let after = support::transpile_path(&copy).run();
  std::fs::remove_dir_all(&dir).ok();
  assert_eq!(before, after);
  assert!(!before.is_empty(), "the fixture prints its results");
}
