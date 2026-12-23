//! Industrial/voltaic#38 and #50: `--json` prints one versioned document,
//! `{"schema": 1, "diagnostics": [...]}`, on stdout, for `build`, `check`,
//! `fmt`, `gen` and the Rust-check command (`docs/120 - 122 - Program Skeleton.md` §6.1).
//! The programs are the existing fixtures under `tests/check/`.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn voltaic(args: &[&str]) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .current_dir(root())
    .output()
    .expect("should run the voltaic binary")
}

fn scratch(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-json-{}-{tag}", std::process::id()));
  std::fs::remove_dir_all(&dir).ok();
  std::fs::create_dir_all(&dir).expect("should make a scratch directory");
  dir
}

fn document(out: &Output) -> serde_json::Value {
  assert!(
    out.stderr.is_empty(),
    "stderr should be empty: {}",
    String::from_utf8_lossy(&out.stderr)
  );
  let value: serde_json::Value =
    serde_json::from_slice(&out.stdout).expect("stdout should be one JSON document");
  assert_eq!(value["schema"], 1);
  value
}

fn assert_syntax_error(out: &Output) {
  assert!(!out.status.success());
  let found = document(out);
  let first = &found["diagnostics"][0];
  assert!(first["code"].as_str().is_some_and(|c| c.starts_with("VLT")));
  assert_eq!(first["severity"], "error");
  for key in ["line", "column", "end_line", "end_column"] {
    assert!(first[key].as_u64().is_some_and(|n| n >= 1), "{key}");
  }
  assert!(
    first["path"]
      .as_str()
      .is_some_and(|p| p.ends_with("syntax.vlt"))
  );
}

#[test]
fn build_reports_a_syntax_error_as_json() {
  let dir = scratch("build");
  let out = dir.join("syntax.vrs");
  let result = voltaic(&[
    "build",
    "crates/voltaic-cli/tests/check/syntax.vlt",
    "--json",
    "-o",
    out.to_str().expect("utf-8 path"),
  ]);
  assert_syntax_error(&result);
  std::fs::remove_dir_all(&dir).ok();
}

#[test]
fn a_clean_build_prints_an_empty_document() {
  let dir = scratch("clean");
  let out = dir.join("clean.vrs");
  let result = voltaic(&[
    "build",
    "crates/voltaic-cli/tests/check/clean.vlt.md",
    "--json",
    "-o",
    out.to_str().expect("utf-8 path"),
  ]);
  assert!(result.status.success());
  assert!(document(&result)["diagnostics"].is_array());
  std::fs::remove_dir_all(&dir).ok();
}

#[test]
fn check_reports_a_syntax_error_as_json() {
  let dir = scratch("check");
  let out = dir.join("syntax.vrs");
  let result = voltaic(&[
    "check",
    "crates/voltaic-cli/tests/check/syntax.vlt",
    "--json",
    "-o",
    out.to_str().expect("utf-8 path"),
  ]);
  assert_syntax_error(&result);
  std::fs::remove_dir_all(&dir).ok();
}

#[test]
fn fmt_check_reports_a_syntax_error_as_json() {
  assert_syntax_error(&voltaic(&[
    "fmt",
    "--check",
    "--json",
    "crates/voltaic-cli/tests/check/syntax.vlt",
  ]));
}

#[test]
fn gen_check_lists_what_is_out_of_date() {
  let dir = scratch("gen");
  let src = dir.join("src");
  std::fs::create_dir_all(&src).expect("should make src");
  std::fs::copy(
    root().join("crates/voltaic-cli/tests/check/clean.vlt.md"),
    src.join("clean.vlt.md"),
  )
  .expect("should copy the fixture");
  let out = dir.join("out");
  std::fs::create_dir_all(&out).expect("should make out");
  let result = voltaic(&[
    "gen",
    "--check",
    "--json",
    src.to_str().expect("utf-8 path"),
    out.to_str().expect("utf-8 path"),
  ]);
  assert!(!result.status.success());
  let found = document(&result);
  assert!(
    found["out_of_date"]
      .as_array()
      .is_some_and(|l| !l.is_empty())
  );
  std::fs::remove_dir_all(&dir).ok();
}
