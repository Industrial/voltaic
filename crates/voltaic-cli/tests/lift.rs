//! `voltaic lift` end to end (Industrial/voltaic#57, doc 86 §8.13).
//!
//! Each `tests/lift/<case>.rs` is lifted by the binary and what it reports on
//! stderr is compared with `<case>.stderr`. A case whose name starts with
//! `unverified` is lifted with `--unverified`, and one whose name starts with
//! `idiomatic` with `--idiomatic`. These expectations are also the
//! corpus `code_coverage.rs` reads for `VLT0197`, `VLT0198` and `VLT0199`.
//! `crates/voltaic-lift/tests/lift.rs` checks the lifted text itself.
//!
//! `VOLTAIC_UPDATE=1` rewrites the expectations and then fails.

use std::path::PathBuf;
use std::process::Command;

#[test]
fn every_case_reports_as_recorded() {
  let root = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
  let dir = root.join("tests/lift");
  let update = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let mut cases: Vec<PathBuf> = std::fs::read_dir(&dir)
    .expect("tests/lift should exist")
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| p.extension().is_some_and(|x| x == "rs"))
    .collect();
  cases.sort();
  assert!(!cases.is_empty(), "tests/lift should hold cases");
  let mut changed = Vec::new();
  for case in cases {
    let name = case
      .file_stem()
      .expect("a case has a name")
      .to_string_lossy()
      .to_string();
    let relative = format!("tests/lift/{name}.rs");
    let mut command = Command::new(env!("CARGO_BIN_EXE_voltaic"));
    command
      .current_dir(&root)
      .args(["lift", &relative, "--out", "/dev/null"]);
    if name.starts_with("idiomatic") {
      command.arg("--idiomatic");
    }
    if name.starts_with("unverified") {
      command.arg("--unverified");
    }
    let output = command.output().expect("voltaic should start");
    let stderr = String::from_utf8_lossy(&output.stderr).to_string();
    let expected_path = case.with_extension("stderr");
    let expected = std::fs::read_to_string(&expected_path).unwrap_or_default();
    if expected != stderr {
      if update {
        std::fs::write(&expected_path, &stderr).expect("should write an expectation");
      }
      changed.push(expected_path.display().to_string());
    }
  }
  assert!(
    changed.is_empty(),
    "these expectations differ{}:\n  {}",
    if update {
      " and were rewritten"
    } else {
      "; rerun with VOLTAIC_UPDATE=1 and review"
    },
    changed.join("\n  ")
  );
}
