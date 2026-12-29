//! `voltaic check` skips rustc when nothing rustc reads has changed (#538).
//!
//! Doc 143 §5.7. Each case copies a fixture from `tests/skip/` over one
//! scratch `main.vlt`, runs `voltaic check --explain-skip`, and reads the
//! reporter's line, `rustc: ran` or `rustc: skipped …`, rather than timing
//! anything. The store is a scratch directory of its own
//! (`VOLTAIC_CHECK_STORE`), so the cases cannot see each other's records or the
//! repository's.
//!
//! The key is the token stream of the emitted Rust, not the definitions'
//! hashes (§5.2): a `--` comment or a layout change leaves it alone, and a
//! literal, a renamed local, a `RUSTFLAGS` change or a run with a warning do
//! not.

use std::path::{Path, PathBuf};
use std::process::Command;

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/skip")
    .join(name)
}

struct Scratch {
  dir: PathBuf,
}

impl Scratch {
  fn new(tag: &str) -> Self {
    let dir = Path::new(env!("CARGO_MANIFEST_DIR"))
      .join("../../target/skip-test")
      .join(format!("{tag}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(dir.join("store")).expect("should create the scratch directory");
    Scratch { dir }
  }

  fn source(&self) -> PathBuf {
    self.dir.join("main.vlt")
  }

  fn put(&self, name: &str) {
    std::fs::copy(fixture(name), self.source()).expect("should copy the fixture");
  }

  /// Runs `voltaic check --explain-skip` with `extra` flags and environment,
  /// and returns whether rustc ran and the run's stderr.
  fn check(&self, flags: &[&str], env: &[(&str, &str)]) -> (bool, String) {
    let mut command = Command::new(env!("CARGO_BIN_EXE_voltaic"));
    command
      .arg("check")
      .arg("--explain-skip")
      .args(flags)
      .arg(self.source())
      .env("VOLTAIC_CHECK_STORE", self.dir.join("store"))
      .env_remove("VOLTAIC_NO_SKIP")
      .env_remove("RUSTFLAGS");
    for (key, value) in env {
      command.env(key, value);
    }
    let run = command.output().expect("should run voltaic check");
    let stderr = String::from_utf8_lossy(&run.stderr).into_owned();
    let ran = stderr.lines().any(|l| l == "rustc: ran");
    let skipped = stderr.lines().any(|l| l.starts_with("rustc: skipped"));
    assert!(
      ran != skipped,
      "the reporter should say exactly once whether rustc ran:\n{stderr}"
    );
    (ran, stderr)
  }
}

impl Drop for Scratch {
  fn drop(&mut self) {
    let _ = std::fs::remove_dir_all(&self.dir);
  }
}

#[test]
fn an_unchanged_file_skips_rustc_the_second_time() {
  let scratch = Scratch::new("unchanged");
  scratch.put("base.vlt");
  assert!(
    scratch.check(&[], &[]).0,
    "the first check has no record to reuse"
  );
  assert!(
    !scratch.check(&[], &[]).0,
    "nothing changed, so rustc is skipped"
  );
}

#[test]
fn a_comment_and_layout_edit_skips_rustc() {
  let scratch = Scratch::new("comment");
  scratch.put("base.vlt");
  scratch.check(&[], &[]);
  scratch.put("comment.vlt");
  let (ran, stderr) = scratch.check(&[], &[]);
  assert!(
    !ran,
    "a `--` comment reaches the Rust only as a comment:\n{stderr}"
  );
}

#[test]
fn a_changed_literal_runs_rustc() {
  let scratch = Scratch::new("literal");
  scratch.put("base.vlt");
  scratch.check(&[], &[]);
  scratch.put("literal.vlt");
  assert!(
    scratch.check(&[], &[]).0,
    "a literal is a token rustc reads"
  );
}

#[test]
fn a_run_with_a_warning_is_never_reused() {
  let scratch = Scratch::new("warning");
  scratch.put("lint.vlt");
  let (ran, stderr) = scratch.check(&[], &[]);
  assert!(ran);
  assert!(
    stderr.contains("snake"),
    "the fixture should trip `non_snake_case`:\n{stderr}"
  );
  let (again, stderr) = scratch.check(&[], &[]);
  assert!(
    again,
    "only a clean run is recorded, so the warning is reported again:\n{stderr}"
  );
}

#[test]
fn a_renamed_local_runs_rustc_because_rustc_reads_the_name() {
  let scratch = Scratch::new("rename");
  scratch.put("base.vlt");
  scratch.check(&[], &[]);
  scratch.put("lint.vlt");
  assert!(
    scratch.check(&[], &[]).0,
    "the hashes ignore a local's name; rustc's lints do not"
  );
}

#[test]
fn rustflags_are_part_of_the_key() {
  let scratch = Scratch::new("rustflags");
  scratch.put("base.vlt");
  scratch.check(&[], &[]);
  assert!(scratch.check(&[], &[("RUSTFLAGS", "-Dwarnings")]).0);
}

#[test]
fn no_skip_and_its_variable_always_run_rustc() {
  let scratch = Scratch::new("noskip");
  scratch.put("base.vlt");
  scratch.check(&[], &[]);
  assert!(scratch.check(&["--no-skip"], &[]).0);
  assert!(scratch.check(&[], &[("VOLTAIC_NO_SKIP", "1")]).0);
  assert!(
    !scratch.check(&[], &[]).0,
    "the record survives a forced run"
  );
}

#[test]
fn verify_skip_runs_rustc_on_a_hit_and_agrees() {
  let scratch = Scratch::new("verify");
  scratch.put("base.vlt");
  scratch.check(&[], &[]);
  let (ran, stderr) = scratch.check(&["--verify-skip"], &[]);
  assert!(ran, "--verify-skip runs rustc on a hit:\n{stderr}");
  assert!(!stderr.contains("internal error"), "{stderr}");
}

#[test]
fn a_corrupted_store_is_a_miss_not_a_failure() {
  let scratch = Scratch::new("corrupt");
  scratch.put("base.vlt");
  scratch.check(&[], &[]);
  for entry in std::fs::read_dir(scratch.dir.join("store")).expect("the store exists") {
    std::fs::write(entry.expect("an entry").path(), "not a key").expect("should corrupt it");
  }
  assert!(scratch.check(&[], &[]).0, "an unreadable record is a miss");
  assert!(!scratch.check(&[], &[]).0, "and the clean run rewrites it");
}
