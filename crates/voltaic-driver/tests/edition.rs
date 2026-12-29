//! A crate's edition default, from its `Cargo.toml` (#532, doc 143 §3.2).
//!
//! ```text
//! tests/edition/test_crate/       [package.metadata.voltaic] edition = "test"
//!   vlt/defaulted.vlt.md          no marker: takes the test edition, so `probe` is refused
//!   vlt/overridden.vlt.md         marked "4.0": the file wins, so `probe` is a name
//! tests/edition/unknown_crate/    edition = "4.7"
//!   vlt/main.vlt.md               VLT0152
//! ```
//!
//! Everything runs in one test because the test edition is read only with
//! `VOLTAIC_TEST_EDITION=1` in the environment, and setting it is
//! process-wide.

use std::path::{Path, PathBuf};

use voltaic_diag::{Code, DiagnosticCode};

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/edition")
}

fn codes(source: &Path) -> Vec<DiagnosticCode> {
  match voltaic_driver::emit_file(source, "case") {
    Ok(_) => Vec::new(),
    Err(diagnostics) => diagnostics.into_iter().map(|d| d.code).collect(),
  }
}

#[test]
fn a_crate_default_governs_its_files_and_a_file_marker_wins() {
  // SAFETY: this is the only test in this binary, so no other thread reads the
  // environment while it is written.
  unsafe { std::env::set_var(voltaic_lexer::TEST_EDITION_VARIABLE, "1") };

  let test_crate = corpus().join("test_crate/vlt");
  assert_eq!(
    voltaic_driver::manifest_edition(&test_crate.join("defaulted.vlt.md")).as_deref(),
    Some("test")
  );

  let defaulted = codes(&test_crate.join("defaulted.vlt.md"));
  assert!(
    !defaulted.is_empty()
      && defaulted
        .iter()
        .all(|c| *c == DiagnosticCode::from(Code::ReservedWord)),
    "the crate's test edition should reserve `probe`, got {defaulted:?}"
  );

  let overridden = codes(&test_crate.join("overridden.vlt.md"));
  assert!(
    overridden.is_empty(),
    "the file's `4.0` marker should win, got {overridden:?}"
  );

  let unknown = codes(&corpus().join("unknown_crate/vlt/main.vlt.md"));
  assert_eq!(unknown, vec![DiagnosticCode::from(Code::EditionUnknown)]);
}
