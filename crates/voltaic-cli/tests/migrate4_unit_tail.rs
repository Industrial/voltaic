//! The `unit_tail` rewrite, #508 (doc 139 §5.4): every `()` line closing a
//! block, and every signature whose whole type is `()`, is deleted one at a
//! time and kept deleted only when the generated Rust is unchanged.
//!
//! `migrate4/unit_tail/tails.vlt.md` has a `()` after a binding, one after
//! `print`, one after a call in a `-> ()` function, and three `: ()`
//! signatures, one of which stays: `fill` ends in `counts.insert`, and
//! without its signature it would return the `Option` that gives back.
//! `tails.migrated.vlt.md` is the expected text; `VOLTAIC_UPDATE=1` rewrites
//! it and then fails.

use std::path::{Path, PathBuf};

use voltaic_driver::{migrate_text, prose_of, selected};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4/unit_tail")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

#[test]
fn redundant_unit_tails_go_and_a_meaningful_signature_stays() {
  let path = fixture("tails.vlt.md");
  let page = read(&path);
  let rewrites = selected(Some("unit_tail"), None).expect("the rewrite is registered");
  let outcome = migrate_text(&path, &page, &rewrites, no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert_eq!(outcome.applied, vec!["unit_tail"]);
  assert_eq!(
    prose_of(&path, &outcome.text),
    prose_of(&path, &page),
    "the prose is untouched"
  );
  let expected = fixture("tails.migrated.vlt.md");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let again = migrate_text(&path, &outcome.text, &rewrites, no_sidecar);
  assert!(
    again.applied.is_empty(),
    "a migrated file is unchanged by a second run"
  );
}

/// `migrate4/unit_tail/unbuilt.vlt.md` does not build and has nothing to delete,
/// so the rewrite passes it unchanged rather than refusing it: the refusal belongs
/// to a later rewrite that has an edit to hold to Rust (#505).
#[test]
fn a_file_that_does_not_build_with_nothing_to_delete_is_not_refused() {
  let path = fixture("unbuilt.vlt.md");
  let page = read(&path);
  let rewrites = selected(Some("unit_tail"), None).expect("the rewrite is registered");
  let outcome = migrate_text(&path, &page, &rewrites, no_sidecar);
  assert_eq!(
    outcome.stopped, None,
    "nothing was proposed, so nothing refuses"
  );
  assert!(outcome.applied.is_empty(), "nothing changed");
  assert_eq!(outcome.text, page);
}

/// `migrate4/unit_tail/unbuilt_tail.vlt.md` does not build and has a `()` to
/// delete, so the deletion has no Rust to be held to and the rewrite refuses.
#[test]
fn a_file_that_does_not_build_with_a_tail_is_refused() {
  let path = fixture("unbuilt_tail.vlt.md");
  let page = read(&path);
  let rewrites = selected(Some("unit_tail"), None).expect("the rewrite is registered");
  let outcome = migrate_text(&path, &page, &rewrites, no_sidecar);
  let stopped = outcome.stopped.expect("the rewrite should refuse");
  assert_eq!(stopped.rewrite, "unit_tail");
  assert!(
    stopped
      .refusal
      .reason
      .starts_with("the file does not build"),
    "refused for the build: {}",
    stopped.refusal.reason
  );
  assert_eq!(outcome.text, page);
}
