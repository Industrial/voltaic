//! The `with` rewrite, #526 (doc 141 §7.3): the effect handler `with h`
//! becomes `do h`, and the callback bind `with v = f args` becomes the lambda
//! it stood for, each emitting the Rust the `with` form did.
//!
//! `migrate4/with/both.vlt.md` has nested handlers, one built from a record,
//! and two binds, with a one-line and a two-line rest;
//! `both.migrated.vlt.md` is the expected text. `VOLTAIC_UPDATE=1` rewrites it
//! and then fails. The rewrite is not in the default pass yet, so the test
//! runs it by its constant.

use std::path::{Path, PathBuf};

use voltaic_driver::{WITH_DO, migrate_text, prose_of};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4/with")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

#[test]
fn handlers_become_do_and_binds_become_their_lambdas() {
  let path = fixture("both.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[WITH_DO], no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert_eq!(outcome.applied, vec!["with"]);
  assert_eq!(
    prose_of(&path, &outcome.text),
    prose_of(&path, &page),
    "the prose is untouched"
  );
  let expected = fixture("both.migrated.vlt.md");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let again = migrate_text(&path, &outcome.text, &[WITH_DO], no_sidecar);
  assert!(
    again.applied.is_empty(),
    "a migrated file is unchanged by a second run"
  );
}
