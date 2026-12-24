//! The `mut`, `borrow` and `move` rewrites, #518, #514 and #519 (doc 141 §4.4, §6.4,
//! §8.4): each
//! deletes what its inference would write anyway, gated on byte-identical
//! Rust. Neither is registered in the default pass yet, so the test hands the
//! rewrite to the run itself.
//!
//! `migrate4/{mut,borrow,move}/written.vlt.md` each
//! hold deletions and one case kept, named in their prose; the
//! `.migrated.vlt.md` beside each is the expected text. `VOLTAIC_UPDATE=1`
//! rewrites it and then fails.

use std::path::{Path, PathBuf};

use voltaic_driver::{BORROW, MOVE, MUT, Rewrite, migrate_text, prose_of};

fn fixture(topic: &str, name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4")
    .join(topic)
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

fn migrates(topic: &str, rewrite: Rewrite) {
  let path = fixture(topic, "written.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[rewrite], no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert_eq!(outcome.applied, vec![rewrite.name]);
  assert_eq!(
    prose_of(&path, &outcome.text),
    prose_of(&path, &page),
    "the prose is untouched"
  );
  let expected = fixture(topic, "written.migrated.vlt.md");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let again = migrate_text(&path, &outcome.text, &[rewrite], no_sidecar);
  assert!(
    again.applied.is_empty(),
    "a migrated file is unchanged by a second run"
  );
}

#[test]
fn an_inferable_mut_goes_and_an_unused_one_stays() {
  migrates("mut", MUT);
}

#[test]
fn an_inferable_borrow_goes_and_a_generic_one_stays() {
  migrates("borrow", BORROW);
}

#[test]
fn an_inferable_move_goes_and_an_unseen_one_stays() {
  migrates("move", MOVE);
}
