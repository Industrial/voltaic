//! `voltaic fmt` and `voltaic fmt --check` take a directory and read every `.vlt`
//! and `.vlt.md` under it, skipping hidden entries, so `voltaic fmt src/` works as
//! `docs/MIGRATION.md` tells the reader to run it (Industrial/voltaic#747).
//!
//! The tree is built in a scratch directory from two existing unformatted fixtures
//! and their expectations: `voltaic-fmt`'s `four_zero.vlt` beside
//! `four_zero.canonical.vlt`, and `fmt_literate/messy.vlt.md` beside
//! `messy.formatted`. A copy under a hidden directory must be left alone.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn manifest() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

fn plain_fixture() -> PathBuf {
  manifest().join("../voltaic-fmt/tests/fmt/four_zero.vlt")
}

fn plain_expected() -> String {
  read(&manifest().join("../voltaic-fmt/tests/fmt/four_zero.canonical.vlt"))
}

fn literate_fixture() -> PathBuf {
  manifest().join("tests/fmt_literate/messy.vlt.md")
}

fn literate_expected() -> String {
  read(&manifest().join("tests/fmt_literate/messy.formatted"))
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn copy(from: &Path, to: &Path) {
  std::fs::create_dir_all(to.parent().expect("a parent")).expect("should make the directory");
  std::fs::copy(from, to).unwrap_or_else(|e| panic!("should copy {}: {e}", from.display()));
}

/// A scratch tree: `src/a.vlt`, `src/deep/b.vlt.md`, and `src/.hidden/c.vlt`.
fn tree(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-fmt-dir-{}-{tag}", std::process::id()));
  std::fs::remove_dir_all(&dir).ok();
  copy(&plain_fixture(), &dir.join("src/a.vlt"));
  copy(&literate_fixture(), &dir.join("src/deep/b.vlt.md"));
  copy(&plain_fixture(), &dir.join("src/.hidden/c.vlt"));
  dir
}

fn fmt(args: &[&str], dir: &Path) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("fmt")
    .args(args)
    .current_dir(dir)
    .output()
    .expect("should run the voltaic binary")
}

#[test]
fn fmt_formats_every_source_under_a_directory() {
  let dir = tree("write");
  let out = fmt(&["src"], &dir);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  assert_eq!(read(&dir.join("src/a.vlt")), plain_expected());
  assert_eq!(read(&dir.join("src/deep/b.vlt.md")), literate_expected());
  assert_eq!(
    read(&dir.join("src/.hidden/c.vlt")),
    read(&plain_fixture()),
    "a hidden directory is skipped"
  );
  std::fs::remove_dir_all(&dir).ok();
}

#[test]
fn fmt_check_lists_the_unformatted_sources_under_a_directory() {
  let dir = tree("check");
  let out = fmt(&["--check", "src"], &dir);
  let stderr = String::from_utf8_lossy(&out.stderr);
  assert!(!out.status.success(), "{stderr}");
  assert!(stderr.contains("src/a.vlt"), "{stderr}");
  assert!(stderr.contains("src/deep/b.vlt.md"), "{stderr}");
  assert!(!stderr.contains(".hidden"), "{stderr}");
  assert_eq!(
    read(&dir.join("src/a.vlt")),
    read(&plain_fixture()),
    "--check writes nothing"
  );
  std::fs::remove_dir_all(&dir).ok();
}
