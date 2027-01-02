//! The `propagate` rewrite, #513 (doc 140 §7.4): 3.0's `--propagate`
//! extended to every file. It adds `@!voltaic::propagate`, writes `~` before
//! each call whose `Result` is the value wanted, and deletes each `?` the
//! compiler now supplies, holding every step to the Rust the file built to.
//!
//! `migrate4/propagate/calls.vlt.md` has one written `?` and one kept
//! `Result`; `calls.migrated.vlt.md` is the expected text. `VOLTAIC_UPDATE=1`
//! rewrites it and then fails. The rewrite is not in the default pass yet, so
//! the test runs it by its constant.

use std::path::{Path, PathBuf};

use voltaic_driver::{PROPAGATE, migrate_text, prose_of};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4/propagate")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

#[test]
fn a_file_is_armed_with_its_question_marks_dropped_and_its_kept_value_marked() {
  let path = fixture("calls.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[PROPAGATE], no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert_eq!(outcome.applied, vec!["propagate"]);
  assert_eq!(
    prose_of(&path, &outcome.text),
    prose_of(&path, &page),
    "the prose is untouched"
  );
  let expected = fixture("calls.migrated.vlt.md");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let again = migrate_text(&path, &outcome.text, &[PROPAGATE], no_sidecar);
  assert!(
    again.applied.is_empty(),
    "a migrated file is unchanged by a second run"
  );
}

/// #505: when the first code line has a doc of its own, as on a page whose first
/// block `synonym` emptied, the attribute goes above the first code line nothing
/// documents, and `propagate_default` then deletes it with the Rust unchanged.
#[test]
fn the_attribute_does_not_part_a_doc_from_its_item() {
  let path = fixture("documented.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[PROPAGATE], no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert_eq!(outcome.applied, vec!["propagate"]);
  let expected = fixture("documented.migrated.vlt.md");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let pass = voltaic_driver::selected(Some("propagate_default"), None).expect("registered");
  let cleared = migrate_text(&path, &outcome.text, &pass, no_sidecar);
  assert_eq!(cleared.stopped, None, "propagate_default deletes it again");
  assert!(
    !cleared.text.contains("@!voltaic::propagate"),
    "{}",
    cleared.text
  );
}

/// #785: a file rustc rejects as 3.x read it, and accepts armed, already relies on
/// #513's propagation, so the rewrite writes no `~` and leaves it for review.
#[test]
fn a_file_that_already_relies_on_propagation_gets_no_tilde() {
  let path = fixture("relies.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[PROPAGATE], no_sidecar);
  assert_eq!(outcome.stopped, None);
  assert!(outcome.applied.is_empty(), "{}", outcome.text);
  assert_eq!(outcome.text, page);
  assert!(
    outcome
      .manual
      .iter()
      .any(|(_, site)| site.reason.contains("#785")),
    "{:?}",
    outcome.manual
  );
}

/// A file both readings build: the call it discards propagates under 4.0 and is kept
/// under 3.x, and rustc accepts each. The rewrite cannot tell which the file was written
/// for, so it writes no `~`, which would change the 4.0 Rust of a file that already
/// means it, and reports the file for review. Before this, the gate held the file to
/// the 3.x reading alone and wrote `_ = ~checked n` (#513).
#[test]
fn a_file_both_readings_build_gets_no_tilde() {
  let path = fixture("ambiguous.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[PROPAGATE], no_sidecar);
  assert_eq!(outcome.stopped, None);
  assert!(outcome.applied.is_empty(), "{}", outcome.text);
  assert_eq!(outcome.text, page);
  assert!(
    outcome
      .manual
      .iter()
      .any(|(_, site)| site.reason.contains("both readings")),
    "{:?}",
    outcome.manual
  );
}

/// Runs `propagate` over `case` and checks the file is left unchanged and reported
/// for review with a reason naming `needle`, not refused.
fn reviewed(case: &str, needle: &str) {
  let path = fixture(case);
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[PROPAGATE], no_sidecar);
  assert_eq!(outcome.stopped, None);
  assert!(outcome.applied.is_empty(), "{}", outcome.text);
  assert_eq!(outcome.text, page);
  assert!(
    outcome
      .manual
      .iter()
      .any(|(_, site)| site.reason.contains(needle)),
    "{:?}",
    outcome.manual
  );
}

/// #505: the survey finds no site to mark in `key_line emitted $ &item.kind`, yet
/// armed the call propagates. rustc is asked as it is for a file with sites, and
/// the file, which builds only armed, is read as relying on propagation.
#[test]
fn a_file_with_no_site_to_mark_whose_rust_changes_armed_is_asked_of_rustc() {
  reviewed("unmarked.vlt.md", "#785");
}

/// #505: `load` has no signature and no type at all as 3.x read it, so the file
/// does not build unarmed; armed it does, so it already relies on propagation.
#[test]
fn a_file_that_builds_only_armed_gets_no_tilde() {
  reviewed("unbuilt.vlt.md", "does not build as 3.x read it");
}
