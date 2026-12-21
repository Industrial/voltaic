//! `voltaic lift`'s acceptance criteria (Industrial/voltaic#57, doc 129–131).
//!
//! 1. Every golden's expected `.vrs` lifts, and the lifted `.vlt` builds back to
//!    the same Rust: the token comparison #329's gates use, item by item.
//! 2. One real Rust file from this repository lifts, builds and passes its own
//!    tests.
//! 3. What cannot be lifted is kept verbatim in a `rust` block and listed with
//!    its span; nothing is dropped. Each fixture under `tests/lift/` records its
//!    lifted `.vlt` and its `.hatches`, the list `voltaic lift` reports.
//!
//! `VOLTAIC_UPDATE=1` rewrites the fixtures' expectations and then fails, so a
//! changed expectation is reviewed rather than absorbed. A fixture whose name
//! starts with `idiomatic` is lifted with `--idiomatic`.

use std::path::{Path, PathBuf};
use std::process::Command;

use voltaic_lift::{Lifted, lift_as};

fn workspace_root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn lift_file(path: &Path) -> Lifted {
  lift_file_as(path, false)
}

/// `idiomatic` is `voltaic lift --idiomatic`: the rewrites of doc 129–131 §8.
fn lift_file_as(path: &Path, idiomatic: bool) -> Lifted {
  let source =
    std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
  lift_as(&source, &path.with_extension("vlt"), true, idiomatic)
    .unwrap_or_else(|e| panic!("{} should lift: {e}", path.display()))
}

fn hatches(lifted: &Lifted) -> String {
  let mut out = String::new();
  for hatch in &lifted.hatches {
    out.push_str(&format!(
      "{}:{}: {}: {}\n",
      hatch.line, hatch.column, hatch.what, hatch.reason
    ));
  }
  out
}

fn sorted(dir: &Path, extension: &str) -> Vec<PathBuf> {
  let mut out: Vec<PathBuf> = std::fs::read_dir(dir)
    .unwrap_or_else(|e| panic!("should read {}: {e}", dir.display()))
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| p.extension().is_some_and(|x| x == extension))
    .collect();
  out.sort();
  out
}

#[test]
fn every_fixture_lifts_as_recorded() {
  let dir = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/lift");
  let update = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let mut changed = Vec::new();
  let fixtures = sorted(&dir, "rs");
  assert!(!fixtures.is_empty(), "tests/lift should hold fixtures");
  for input in fixtures {
    let idiomatic = input
      .file_stem()
      .is_some_and(|s| s.to_string_lossy().starts_with("idiomatic"));
    let lifted = lift_file_as(&input, idiomatic);
    assert!(
      lifted.verified,
      "{} does not round-trip: {:?}",
      input.display(),
      lifted.note
    );
    for (path, text) in [
      (input.with_extension("vlt"), lifted.text.clone()),
      (input.with_extension("hatches"), hatches(&lifted)),
    ] {
      let recorded = std::fs::read_to_string(&path).unwrap_or_default();
      if recorded != text {
        if update {
          std::fs::write(&path, &text).expect("should write an expectation");
        }
        changed.push(path.display().to_string());
      }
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

/// Criterion 1, over all of `tests/golden/`, as written and with `--idiomatic`.
#[test]
fn every_golden_round_trips() {
  let mut failed = Vec::new();
  for golden in sorted(&workspace_root().join("tests/golden"), "vrs") {
    for idiomatic in [false, true] {
      let lifted = lift_file_as(&golden, idiomatic);
      if !lifted.verified {
        failed.push(format!(
          "{} (idiomatic: {idiomatic}): {:?}",
          golden.display(),
          lifted.note
        ));
      }
    }
  }
  assert!(
    failed.is_empty(),
    "these goldens do not round-trip:\n  {}",
    failed.join("\n  ")
  );
}

/// The first `rustc` that answers `--version` like rustc (AGENTS.md: a path that
/// exists is not a path that works).
fn rustc() -> PathBuf {
  let mut candidates: Vec<PathBuf> = std::env::var_os("RUSTC")
    .map(PathBuf::from)
    .into_iter()
    .collect();
  candidates.push(PathBuf::from("rustc"));
  for candidate in candidates {
    let answered = Command::new(&candidate).arg("--version").output();
    if answered
      .is_ok_and(|o| o.status.success() && String::from_utf8_lossy(&o.stdout).starts_with("rustc "))
    {
      return candidate;
    }
  }
  panic!("no rustc answered `--version` like rustc");
}

/// Criterion 2. `line_cap.rs` is a test of this repository with no dependency
/// beyond `std`, so the Rust built from its lifted `.vlt` compiles with `rustc
/// --test` alone, and its test then checks this workspace, as the original does.
#[test]
fn a_file_from_this_repository_lifts_builds_and_passes_its_tests() {
  let cli = workspace_root().join("crates/voltaic-cli");
  let lifted = lift_file(&cli.join("tests/line_cap.rs"));
  assert!(
    lifted.verified,
    "line_cap.rs does not round-trip: {:?}",
    lifted.note
  );
  assert!(lifted.text.contains("no_source_file_exceeds_the_line_cap"));

  let scratch = std::env::temp_dir().join(format!("voltaic-lift-{}", std::process::id()));
  std::fs::create_dir_all(&scratch).expect("should make a scratch directory");
  let rust = scratch.join("line_cap.rs");
  std::fs::write(&rust, &lifted.generated).expect("should write the generated Rust");
  let binary = scratch.join("line_cap");
  let built = Command::new(rustc())
    .args(["--edition", "2024", "--test", "-o"])
    .arg(&binary)
    .arg(&rust)
    .env("CARGO_MANIFEST_DIR", &cli)
    .output()
    .expect("rustc should start");
  assert!(
    built.status.success(),
    "the lifted file does not compile:\n{}",
    String::from_utf8_lossy(&built.stderr)
  );
  let ran = Command::new(&binary)
    .output()
    .expect("the test binary should start");
  std::fs::remove_dir_all(&scratch).ok();
  assert!(
    ran.status.success(),
    "the lifted file's tests fail:\n{}",
    String::from_utf8_lossy(&ran.stdout)
  );
  assert!(String::from_utf8_lossy(&ran.stdout).contains("1 passed"));
}
