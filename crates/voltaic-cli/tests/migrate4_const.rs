//! The `const` rewrite, #521 (doc 140 §10.4): a `const` marker on a private
//! function is deleted where inference gives the same Rust, and kept where it
//! does not. `migrate4/const/markers.migrated.vlt.md` is the expected text;
//! `VOLTAIC_UPDATE=1` rewrites it and then fails.

use std::path::{Path, PathBuf};

use voltaic_driver::{CONST_INFERRED, migrate_text, prose_of};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4/const")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

#[test]
fn a_marker_inference_reproduces_goes_and_one_it_does_not_stays() {
  let path = fixture("markers.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[CONST_INFERRED], no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert_eq!(outcome.applied, vec!["const"]);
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
  let again = migrate_text(&path, &outcome.text, &[CONST_INFERRED], no_sidecar);
  assert!(
    again.applied.is_empty(),
    "a migrated file is unchanged by a second run"
  );
}
