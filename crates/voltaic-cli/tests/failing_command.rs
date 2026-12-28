//! A failing command runs once (#650).
//!
//! `main` used to name `run::run` in two guards. The diagnostic a failing
//! `build` prints is its side effect, so it must appear exactly once.

use std::path::PathBuf;
use std::process::Command;

fn fixture() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/ui/empty_body.vlt.md")
}

#[test]
fn a_failing_command_reports_its_failure_once() {
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(fixture())
    .arg("--plain")
    .arg("-o")
    .arg(std::env::temp_dir().join("voltaic-failing-command-discard.vrs"))
    .output()
    .expect("should run voltaic");
  assert!(!out.status.success(), "the fixture is a rejected program");
  let stderr = String::from_utf8_lossy(&out.stderr);
  let reports = stderr
    .lines()
    .filter(|line| line.starts_with("error"))
    .count();
  assert_eq!(reports, 1, "the command ran more than once:\n{stderr}");
}

#[test]
fn main_names_the_dispatcher_once() {
  let source = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("vlt/main.vlt.md");
  let text = std::fs::read_to_string(&source).expect("should read main.vlt.md");
  assert_eq!(
    text.matches("run::run").count() + text.matches("run.run ").count(),
    1,
    "{}",
    source.display()
  );
}
