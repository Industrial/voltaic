//! The `record` rewrite, #515 (doc 141 §2.5): a braced construction becomes
//! the labelled form, gated on identical Rust.
//!
//! - `migrate4/record/constructions.vlt.md` holds the shapes it relabels: one
//!   line, a shorthand, a spread, a nested construction, one too long for a
//!   line, one with a value that is not one operand, an unbracketed argument
//!   a borrowed argument and a variant. `constructions.migrated.vlt.md` is
//!   its expected text.
//! - `migrate4/record/value_update.vlt.md` holds the value-only update, the
//!   design's manual case, which the rewrite refuses.
//!
//! `VOLTAIC_UPDATE=1` rewrites the expected text and then fails, so a changed
//! expectation is reviewed rather than absorbed.

use std::path::{Path, PathBuf};

use voltaic_driver::{migrate_text, prose_of, selected};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4/record")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

/// The library run does not compare sidecars; that is the binary's.
fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

#[test]
fn braced_constructions_become_labelled_with_the_rust_unchanged() {
  let path = fixture("constructions.vlt.md");
  let page = read(&path);
  let rewrites = selected(Some("record"), None).expect("the rewrite is registered");
  let outcome = migrate_text(&path, &page, &rewrites, no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert_eq!(outcome.applied, vec!["record"]);
  assert_eq!(
    prose_of(&path, &outcome.text),
    prose_of(&path, &page),
    "the prose is untouched"
  );
  let expected = fixture("constructions.migrated.vlt.md");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let again = migrate_text(&path, &outcome.text, &rewrites, no_sidecar);
  assert_eq!(
    again.text, outcome.text,
    "a migrated file is unchanged by a second run"
  );
  assert!(again.applied.is_empty());
}

#[test]
fn a_value_only_update_is_refused_as_manual() {
  let path = fixture("value_update.vlt.md");
  let page = read(&path);
  let rewrites = selected(Some("record"), None).expect("the rewrite is registered");
  let outcome = migrate_text(&path, &page, &rewrites, no_sidecar);
  let stopped = outcome
    .stopped
    .expect("the update has no mechanical answer");
  assert_eq!(stopped.rewrite, "record");
  assert_eq!(stopped.refusal.line, Some(19), "the update's line");
  assert!(
    stopped.refusal.reason.starts_with("manual:"),
    "{}",
    stopped.refusal.reason
  );
  assert!(
    stopped.refusal.reason.contains("Point x: 99 ...p"),
    "{}",
    stopped.refusal.reason
  );
  assert_eq!(outcome.text, page, "a refused file is left as it was");
}
