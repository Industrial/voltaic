//! Running git from a test without the environment of a git hook.
//!
//! A git hook runs with `GIT_DIR`, `GIT_INDEX_FILE` and often `GIT_WORK_TREE`
//! exported for the repository being committed to, and `git -c` passes its
//! settings down as `GIT_CONFIG_PARAMETERS`. A test run from a pre-commit hook
//! inherits all of them, and so does every git it starts: a scratch
//! repository's `git init` then re-initialises the hook's repository instead —
//! which is how a worktree's index was rewritten and the main checkout's
//! `core.bare` was found flipped to `true` — and `git add` stages into the
//! hook's index.
//!
//! Every test that starts git, or starts `voltaic` where `voltaic` starts git,
//! builds the command here. `git_isolation.rs` fails on a test that spawns git
//! any other way.
//!
//! Included with `mod isolated_git;` (a directory with `mod.rs`, so cargo does
//! not build it as a test of its own); `voltaic-seed`'s tests include it by
//! path.

#![allow(dead_code)]

use std::ffi::OsStr;
use std::process::Command;

/// The variables that point git at a repository, an index or a work tree.
pub const GIT_ENVIRONMENT: &[&str] = &[
  "GIT_DIR",
  "GIT_WORK_TREE",
  "GIT_INDEX_FILE",
  "GIT_COMMON_DIR",
  "GIT_OBJECT_DIRECTORY",
  "GIT_ALTERNATE_OBJECT_DIRECTORIES",
  "GIT_NAMESPACE",
  "GIT_PREFIX",
  "GIT_CONFIG",
  "GIT_CONFIG_GLOBAL",
  "GIT_CONFIG_SYSTEM",
  "GIT_CONFIG_NOSYSTEM",
  "GIT_CONFIG_PARAMETERS",
  "GIT_CONFIG_COUNT",
];

/// Whether a variable is one `isolate` removes: every name above, and every
/// `GIT_CONFIG_KEY_<n>` and `GIT_CONFIG_VALUE_<n>` that `GIT_CONFIG_COUNT`
/// numbers.
pub fn is_repository_variable(name: &OsStr) -> bool {
  let name = name.to_string_lossy();
  GIT_ENVIRONMENT.contains(&name.as_ref()) || name.starts_with("GIT_CONFIG")
}

/// Removes every repository variable from the child's environment, whether the
/// test process inherited it or the command was given it.
pub fn isolate(command: &mut Command) -> &mut Command {
  let given: Vec<_> = command
    .get_envs()
    .map(|(name, _)| name.to_os_string())
    .collect();
  let inherited = std::env::vars_os().map(|(name, _)| name);
  let named = GIT_ENVIRONMENT.iter().map(|n| OsStr::new(n).to_os_string());
  for name in given.into_iter().chain(inherited).chain(named) {
    if is_repository_variable(&name) {
      command.env_remove(name);
    }
  }
  command
}

/// A command for `program` with the repository variables removed.
pub fn isolated(program: impl AsRef<OsStr>) -> Command {
  let mut command = Command::new(program);
  isolate(&mut command);
  command
}

/// A git command with the repository variables removed, so it finds its
/// repository from its working directory alone.
pub fn git() -> Command {
  isolated("git")
}
