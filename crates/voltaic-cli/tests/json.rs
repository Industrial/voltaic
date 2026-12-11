//! `--json` on `build`, `check`, `fmt --check` and `gen --check`
//! (Industrial/voltaic#38). `cargo-check --json` is asserted in
//! `cargo_check.rs`, beside the fixture workspace it needs.
//!
//! Every command prints the same versioned document, `voltaic_diag::Report`,
//! which is also what the MCP tools return (`docs/JSON.md`). Two claims:
//!
//! 1. **The shape**, as a blessable file: each case's stdout is compared with
//!    `tests/json/<case>.json`. `VOLTAIC_UPDATE=1` rewrites them and then
//!    fails the run, so a changed shape is reviewed rather than absorbed.
//! 2. **stdout is the document and nothing else**, and the exit code still
//!    says whether the command passed: a consumer parses stdout whole, and a
//!    stray line on it, or a message on stderr for a failure the document
//!    already carries, would make it a second channel to read.

mod support;

use std::path::{Path, PathBuf};
use std::process::Command;

fn manifest() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

/// A fresh scratch directory for one case, outside the repository.
fn scratch(label: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-json-{label}-{}", std::process::id()));
  let _ = std::fs::remove_dir_all(&dir);
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  dir
}

/// Run `voltaic` from the crate root, so fixture paths in the report are the
/// relative ones passed here and the expectations do not depend on where the
/// repository is checked out.
fn run(args: &[&str]) -> (Option<i32>, String, String) {
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .current_dir(manifest())
    .output()
    .expect("should run the voltaic binary");
  (
    out.status.code(),
    String::from_utf8_lossy(&out.stdout).to_string(),
    String::from_utf8_lossy(&out.stderr).to_string(),
  )
}

/// Claim 1: stdout against `tests/json/<case>.json`.
fn expect(case: &str, stdout: &str) {
  let path = manifest().join("tests/json").join(format!("{case}.json"));
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&path, stdout).expect("should write the expectation");
    panic!(
      "{} rewritten; review the diff and run again",
      path.display()
    );
  }
  let expected = std::fs::read_to_string(&path).unwrap_or_else(|e| {
    panic!(
      "{} has no expectation ({e}); run with VOLTAIC_UPDATE=1 to record one",
      path.display()
    )
  });
  assert_eq!(
    stdout,
    expected,
    "{case}: the report differs from {}",
    path.display()
  );
}

/// Claim 2: stdout parses whole, carries the schema version, and its `ok`
/// agrees with the exit code; stderr is empty.
fn well_formed(case: &str, code: Option<i32>, stdout: &str, stderr: &str) {
  let value: serde_json::Value = serde_json::from_str(stdout)
    .unwrap_or_else(|e| panic!("{case}: stdout is not one JSON document ({e}):\n{stdout}"));
  assert_eq!(value["schema"], 1, "{case}: the schema version:\n{stdout}");
  let ok = value["ok"].as_bool().expect("ok should be a boolean");
  assert_eq!(
    code == Some(0),
    ok,
    "{case}: exit {code:?} against ok = {ok}"
  );
  assert!(
    stderr.is_empty(),
    "{case}: stderr should be empty:\n{stderr}"
  );
}

fn case(name: &str, args: &[&str]) {
  let (code, stdout, stderr) = run(args);
  well_formed(name, code, &stdout, &stderr);
  expect(name, &stdout);
}

fn case_in(name: &str, args: &[&str], dir: &Path) {
  let (code, stdout, stderr) = run(args);
  let shown = stdout.replace(&dir.display().to_string(), "<scratch>");
  well_formed(name, code, &stdout, &stderr);
  expect(name, &shown);
}

#[test]
fn build_reports_a_parse_error() {
  let dir = scratch("build-refused");
  let out = dir.join("out.vrs");
  let out = out.to_str().expect("a UTF-8 path");
  case(
    "build_refused",
    &["build", "--json", "-o", out, "tests/json/refused.vlt"],
  );
}

#[test]
fn build_reports_a_clean_program() {
  let dir = scratch("build-clean");
  let out = dir.join("out.vrs");
  let out = out.to_str().expect("a UTF-8 path");
  case(
    "build_clean",
    &["build", "--json", "-o", out, "tests/json/clean.vlt"],
  );
}

#[test]
fn check_reports_a_parse_error() {
  case(
    "check_refused",
    &["check", "--json", "tests/json/refused.vlt"],
  );
}

#[test]
fn check_reports_a_clean_program() {
  if support::skip_without_rustc("check_reports_a_clean_program") {
    return;
  }
  case("check_clean", &["check", "--json", "tests/json/clean.vlt"]);
}

#[test]
fn fmt_check_lists_an_unformatted_file() {
  case(
    "fmt_unformatted",
    &["fmt", "--check", "--json", "tests/json/unformatted.vlt"],
  );
}

#[test]
fn fmt_json_needs_check() {
  let (code, stdout, stderr) = run(&["fmt", "--json", "tests/json/clean.vlt"]);
  assert_ne!(code, Some(0), "`fmt --json` without --check should refuse");
  assert!(stdout.is_empty(), "nothing on stdout:\n{stdout}");
  assert!(
    stderr.contains("--check"),
    "the refusal names --check:\n{stderr}"
  );
}

#[test]
fn gen_check_lists_what_is_out_of_date() {
  let dir = scratch("gen-check");
  let out = dir.join("out");
  let out = out.to_str().expect("a UTF-8 path");
  case_in(
    "gen_out_of_date",
    &["gen", "--check", "--json", "tests/json/tree", out],
    &dir,
  );
}
