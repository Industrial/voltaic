//! The `const` rewrite, #521 (doc 140 §10.4): a `const` marker on a private
//! function is deleted where inference gives the same Rust, and kept where it
//! does not. `migrate4/const/markers.migrated.vlt.md` is the expected text;
//! `associated.migrated.vlt.md` is that of a `pub(crate)` value, an associated
//! constant filling a class's, the ones that keep the keyword and a raw borrow.
//! `VOLTAIC_UPDATE=1` rewrites them and then fails.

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

/// `case.vlt.md` becomes `case.migrated.vlt.md` with its prose untouched, and a
/// second run changes nothing.
fn migrates(case: &str) {
  let path = fixture(&format!("{case}.vlt.md"));
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[CONST_INFERRED], no_sidecar);
  assert_eq!(
    outcome.stopped, None,
    "{case}: the rewrite should pass its gate"
  );
  assert_eq!(outcome.applied, vec!["const"], "{case}");
  assert_eq!(
    prose_of(&path, &outcome.text),
    prose_of(&path, &page),
    "{case}: the prose is untouched"
  );
  let expected = fixture(&format!("{case}.migrated.vlt.md"));
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected), "{case}");
  let again = migrate_text(&path, &outcome.text, &[CONST_INFERRED], no_sidecar);
  assert!(
    again.applied.is_empty(),
    "{case}: a migrated file is unchanged by a second run"
  );
}

#[test]
fn a_marker_inference_reproduces_goes_and_one_it_does_not_stays() {
  migrates("markers");
}

/// #521: `pub(crate) const` and a constant filling a class's lose the keyword;
/// a class's requirement, an inherent constant and `&raw const` keep it.
#[test]
fn a_visibility_and_an_associated_constant_lose_the_keyword_and_a_raw_borrow_keeps_it() {
  migrates("associated");
  let migrated = read(&fixture("associated.migrated.vlt.md"));
  for kept in [
    "  const SIDES : u32",
    "pub const CORNERS Square : u32 = 4",
    "  p = &raw const n",
  ] {
    assert!(migrated.contains(kept), "`{kept}` stays");
  }
}
