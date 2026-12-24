//! The `async` rewrite, #520 (doc 140 §9.4): a written `async` marker is
//! deleted where the body awaits, replaced by `@async` where it does not, and
//! `work = async` becomes `@async` above `work =`, each edit held to the Rust
//! the file built to. `migrate4/async/markers.migrated.vlt.md` is the expected
//! text; `VOLTAIC_UPDATE=1` rewrites it and then fails.

use std::path::{Path, PathBuf};

use voltaic_driver::{ASYNC_INFERRED, migrate_text, prose_of};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4/async")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

#[test]
fn markers_go_where_inferred_and_become_attributes_where_not() {
  let path = fixture("markers.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[ASYNC_INFERRED], no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert_eq!(outcome.applied, vec!["async"]);
  assert_eq!(
    prose_of(&path, &outcome.text),
    prose_of(&path, &page),
    "the prose is untouched"
  );
  let expected = fixture("markers.migrated.vlt.md");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let again = migrate_text(&path, &outcome.text, &[ASYNC_INFERRED], no_sidecar);
  assert!(
    again.applied.is_empty(),
    "a migrated file is unchanged by a second run"
  );
}
