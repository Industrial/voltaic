//! What `voltaic lift` writes is a program `voltaic check` accepts (#515, #816).
//!
//! `voltaic check` parses through the driver's refusing entry point, which refuses
//! every spelling Voltaic 4 retired (`VLT0118`), and then runs rustc. Each case is
//! lifted with the binary and checked with the binary: every fixture under
//! `crates/voltaic-lift/tests/lift/`, one starting `idiomatic` with `--idiomatic`, and
//! `tests/lift_check/records.rs` (a named, a shorthand, a spread and a nested
//! construction). So no case may print `VLT0118`, a warning included, since a `?` the
//! compiler supplies is one.
//!
//! A fixture with no `fn main` is a library, and rustc's check of a lone file builds a
//! binary, so its one allowed error is the missing `main`; every other error refuses it.

use std::path::{Path, PathBuf};
use std::process::Command;

fn cases(root: &Path) -> Vec<PathBuf> {
  let fixtures = root.join("../voltaic-lift/tests/lift");
  let mut out: Vec<PathBuf> = std::fs::read_dir(&fixtures)
    .unwrap_or_else(|e| panic!("should read {}: {e}", fixtures.display()))
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| p.extension().is_some_and(|x| x == "rs"))
    .collect();
  out.sort();
  out.push(root.join("tests/lift_check/records.rs"));
  out
}

/// What is wrong with one case's check, or `None` when it passes.
fn refused(root: &Path, scratch: &Path, input: &Path) -> Option<String> {
  let stem = input
    .file_stem()
    .expect("a case has a name")
    .to_string_lossy()
    .to_string();
  let lifted = scratch.join(format!("{stem}.vlt"));
  let mut lift = Command::new(env!("CARGO_BIN_EXE_voltaic"));
  lift.current_dir(root).arg("lift");
  if stem.starts_with("idiomatic") {
    lift.arg("--idiomatic");
  }
  let lift = lift
    .arg(input)
    .arg("--out")
    .arg(&lifted)
    .output()
    .expect("voltaic should start");
  if !lift.status.success() {
    return Some(format!(
      "voltaic lift failed:\n{}",
      String::from_utf8_lossy(&lift.stderr)
    ));
  }
  let text = std::fs::read_to_string(&lifted).expect("should read the lifted file");
  let source = std::fs::read_to_string(input).expect("should read the case");
  let check = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .env("NO_COLOR", "1")
    .arg("check")
    .arg(&lifted)
    .output()
    .expect("voltaic should start");
  let stderr = String::from_utf8_lossy(&check.stderr).to_string();
  let library = !source.contains("fn main");
  let errors: Vec<&str> = stderr
    .lines()
    .filter(|line| line.trim_start().starts_with('×'))
    .filter(|line| !(library && line.contains("`main` function not found")))
    .collect();
  let passed = if library {
    errors.is_empty()
  } else {
    check.status.success()
  };
  if passed && !stderr.contains("VLT0118") {
    None
  } else {
    Some(format!("voltaic check refused it:\n{stderr}\n{text}"))
  }
}

#[test]
fn every_lifted_fixture_passes_voltaic_check() {
  let root = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
  let scratch = std::env::temp_dir().join(format!("voltaic-lift-check-{}", std::process::id()));
  std::fs::create_dir_all(&scratch).expect("should make a scratch directory");
  let failures: Vec<String> = cases(&root)
    .iter()
    .filter_map(|input| {
      refused(&root, &scratch, input).map(|why| format!("{}: {why}", input.display()))
    })
    .collect();
  let _ = std::fs::remove_dir_all(&scratch);
  assert!(failures.is_empty(), "{}", failures.join("\n\n"));
}

#[test]
fn a_lifted_struct_construction_is_built_with_labels() {
  let root = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
  let scratch = std::env::temp_dir().join(format!("voltaic-lift-records-{}", std::process::id()));
  std::fs::create_dir_all(&scratch).expect("should make a scratch directory");
  let lifted = scratch.join("records.vlt");
  let lift = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .current_dir(&root)
    .args(["lift", "tests/lift_check/records.rs", "--out"])
    .arg(&lifted)
    .output()
    .expect("voltaic should start");
  assert!(
    lift.status.success(),
    "voltaic lift failed:\n{}",
    String::from_utf8_lossy(&lift.stderr)
  );
  let text = std::fs::read_to_string(&lifted).expect("should read the lifted file");
  let _ = std::fs::remove_dir_all(&scratch);
  assert!(
    !text.lines().any(|line| line.trim_end().ends_with('{')),
    "the lifted file should build its records with labels:\n{text}"
  );
}
