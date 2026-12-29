//! No test's git reaches the repository of a git hook it runs under.
//!
//! A pre-commit hook exports `GIT_DIR` and `GIT_INDEX_FILE`, and a test run
//! from it hands them to every git it starts. Then a scratch repository's
//! `git init` re-initialises the hook's repository, and its `git add` stages
//! into the hook's index. That happened: a worktree's index was rewritten, and
//! the main checkout's `core.bare` was found set to `true`.
//!
//! `isolated_git` is the one way a test starts git. The first test here is the
//! accident made on purpose, against two scratch repositories; the second fails
//! on any test that starts git without the helper.

mod isolated_git;

use std::path::{Path, PathBuf};
use std::process::Command;

fn scratch(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!(
    "voltaic-git-isolation-{}-{tag}",
    std::process::id()
  ));
  let _ = std::fs::remove_dir_all(&dir);
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  dir
}

fn bare_setting(repo: &Path) -> String {
  let out = isolated_git::git()
    .args(["config", "--get", "core.bare"])
    .current_dir(repo)
    .output()
    .expect("should run git config");
  String::from_utf8_lossy(&out.stdout).trim().to_string()
}

/// A hook's `GIT_DIR`, `GIT_INDEX_FILE` and `GIT_CONFIG_*` given to the command
/// do not reach git: `git init` in a second directory makes a repository
/// there, and the first repository's `core.bare` and index stay as they were.
#[test]
fn a_hooks_repository_variables_do_not_reach_the_child() {
  let hooked = scratch("hooked");
  let other = scratch("other");
  let init = isolated_git::git()
    .args(["init", "-q"])
    .current_dir(&hooked)
    .output()
    .expect("should run git init");
  assert!(
    init.status.success(),
    "{}",
    String::from_utf8_lossy(&init.stderr)
  );
  assert_eq!(bare_setting(&hooked), "false");

  let mut command = Command::new("git");
  command
    .env("GIT_DIR", hooked.join(".git"))
    .env("GIT_INDEX_FILE", hooked.join(".git/index.hook"))
    .env("GIT_WORK_TREE", &hooked)
    .env("GIT_CONFIG_COUNT", "1")
    .env("GIT_CONFIG_KEY_0", "core.bare")
    .env("GIT_CONFIG_VALUE_0", "true")
    .args(["init", "-q"])
    .current_dir(&other);
  isolated_git::isolate(&mut command);
  let out = command.output().expect("should run git init");
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );

  assert!(
    other.join(".git").is_dir(),
    "git init made no repository in its own directory"
  );
  assert_eq!(
    bare_setting(&hooked),
    "false",
    "the hook's repository was re-initialised"
  );
  assert!(
    !hooked.join(".git/index.hook").exists(),
    "the hook's index was written"
  );

  let env = {
    let mut probe = Command::new("env");
    probe
      .env("GIT_DIR", "/nonexistent")
      .env("GIT_CONFIG_PARAMETERS", "'core.bare'='true'");
    isolated_git::isolate(&mut probe);
    probe.output().expect("should run env")
  };
  let seen = String::from_utf8_lossy(&env.stdout).to_string();
  for line in seen.lines() {
    let name = line.split('=').next().unwrap_or_default();
    assert!(
      !isolated_git::is_repository_variable(std::ffi::OsStr::new(name)),
      "{name} reached the child"
    );
  }

  let _ = std::fs::remove_dir_all(&hooked);
  let _ = std::fs::remove_dir_all(&other);
}

fn rust_files(dir: &Path, into: &mut Vec<PathBuf>) {
  let Ok(entries) = std::fs::read_dir(dir) else {
    return;
  };
  for entry in entries.flatten() {
    let path = entry.path();
    if path.is_dir() {
      rust_files(&path, into);
    } else if path.extension().is_some_and(|e| e == "rs") {
      into.push(path);
    }
  }
}

/// Every test file of every crate starts git through `isolated_git`, never
/// with a bare `Command::new` of it.
#[test]
fn every_test_starts_git_through_the_helper() {
  let crates = Path::new(env!("CARGO_MANIFEST_DIR"))
    .parent()
    .expect("crates/")
    .to_path_buf();
  let bare = concat!("Command::new(", "\"git\")");
  let mut found = Vec::new();
  for entry in std::fs::read_dir(&crates)
    .expect("should read crates/")
    .flatten()
  {
    let mut files = Vec::new();
    rust_files(&entry.path().join("tests"), &mut files);
    for file in files {
      // This file builds the unisolated command on purpose, to show `isolate`
      // undoes it.
      if file.ends_with("voltaic-cli/tests/git_isolation.rs") {
        continue;
      }
      let text = std::fs::read_to_string(&file).unwrap_or_default();
      if text.contains(bare) {
        found.push(file.display().to_string());
      }
    }
  }
  assert!(
    found.is_empty(),
    "these tests start git without `isolated_git`, so under a git hook they act on the \
     hook's repository:\n{}",
    found.join("\n")
  );
}
