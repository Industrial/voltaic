//! Industrial/voltaic#646: every subcommand answers `--help` and `-h` with its
//! own usage, instead of "unknown flag" or taking the flag as an argument, and
//! `voltaic explain <file.vlt>` explains the file rather than reading its name
//! as a function.

use std::path::Path;
use std::process::{Command, Output};

const COMMANDS: &[&str] = &[
  "build",
  "cargo-check",
  "check",
  "dap",
  "diff",
  "eval",
  "explain",
  "fmt",
  "gen",
  "hash",
  "lift",
  "migrate",
  "new",
  "refactor",
  "repl",
  "semver",
  "sig",
  "ts",
  "watch",
];

fn voltaic(dir: &Path, args: &[&str]) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .current_dir(dir)
    .output()
    .expect("should run voltaic")
}

fn scratch(name: &str) -> std::path::PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-help-{name}-{}", std::process::id()));
  let _ = std::fs::remove_dir_all(&dir);
  std::fs::create_dir_all(&dir).expect("should create the scratch directory");
  dir
}

#[test]
fn every_subcommand_answers_help_with_its_own_usage() {
  let dir = scratch("each");
  for command in COMMANDS {
    for flag in ["--help", "-h"] {
      let out = voltaic(&dir, &[command, flag]);
      let stdout = String::from_utf8_lossy(&out.stdout);
      assert!(
        out.status.success(),
        "`voltaic {command} {flag}` should succeed: {}",
        String::from_utf8_lossy(&out.stderr)
      );
      assert!(
        stdout.contains(&format!("usage: voltaic {command}")),
        "`voltaic {command} {flag}` should print its own usage, got {stdout:?}"
      );
    }
  }
  let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn new_help_creates_nothing() {
  let dir = scratch("new");
  let out = voltaic(&dir, &["new", "--help"]);
  assert!(out.status.success());
  let entries = std::fs::read_dir(&dir).expect("read").count();
  assert_eq!(entries, 0, "`new --help` must not create a package");
  let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn explain_of_a_file_explains_the_file() {
  let root = Path::new(env!("CARGO_MANIFEST_DIR"));
  let out = voltaic(root, &["explain", "tests/explain/across.vlt.md"]);
  let stdout = String::from_utf8_lossy(&out.stdout);
  assert!(
    out.status.success(),
    "explaining a file should succeed: {}",
    String::from_utf8_lossy(&out.stderr)
  );
  assert!(
    stdout.contains("across"),
    "the file's function should be explained, got {stdout:?}"
  );
}
