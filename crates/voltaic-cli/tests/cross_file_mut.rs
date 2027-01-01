//! A binding made by another file's constructor and stepped by that file's
//! `&mut self` member is `let mut` (Industrial/voltaic#518).
//!
//! Lattice's query knows this file's definitions only, so a sibling's member is
//! recorded without its receiver's mode, and its constructor's result without a
//! type. The driver reads both from the sibling's sidecar: a row whose receiver
//! is `unique`, a member whose result is its own type, and the result a
//! member returns, so a clone of it has a type. Without the sidecar
//! the binding stays `let`, which rustc then rejects; the `mut` is never guessed.
//!
//! The fixtures are `tests/cross_file_mut/`, copied into a scratch workspace
//! because the sidecar has to be written for the positive case and absent for
//! the negative one.

use std::path::{Path, PathBuf};
use std::process::Command;

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/cross_file_mut")
    .join(name)
}

fn workspace(label: &str) -> PathBuf {
  let root = std::env::temp_dir().join(format!(
    "voltaic-cross-file-mut-{}-{label}",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  std::fs::create_dir_all(root.join("crates/store/vlt")).expect("should create the workspace");
  std::fs::write(root.join("Cargo.toml"), "[workspace]\n").expect("should write the manifest");
  for name in ["store.vlt.md", "user.vlt.md"] {
    std::fs::copy(fixture(name), root.join("crates/store/vlt").join(name))
      .expect("should copy a fixture");
  }
  root
}

fn voltaic(args: &[&Path]) -> bool {
  let mut command = Command::new(env!("CARGO_BIN_EXE_voltaic"));
  for arg in args {
    command.arg(arg);
  }
  command
    .output()
    .expect("should run voltaic")
    .status
    .success()
}

fn built(root: &Path) -> String {
  let out = root.join("user.vrs");
  assert!(
    voltaic(&[
      Path::new("build"),
      &root.join("crates/store/vlt/user.vlt.md"),
      Path::new("-o"),
      &out
    ]),
    "user.vlt.md should transpile"
  );
  std::fs::read_to_string(&out).expect("should read the generated Rust")
}

#[test]
fn a_sibling_constructor_stepped_by_its_unique_member_is_mut() {
  let root = workspace("published");
  assert!(
    voltaic(&[
      Path::new("fmt"),
      Path::new("--sidecars"),
      &root.join("crates/store/vlt/store.vlt.md")
    ]),
    "`voltaic fmt` should write the store's sidecar"
  );
  let rust = built(&root);
  std::fs::remove_dir_all(&root).ok();
  assert_eq!(
    rust.matches("let mut s = Store::new();").count(),
    2,
    "the function's and the test's binding:\n{rust}"
  );
  assert!(
    rust.contains("let mut t = s.tag().clone();"),
    "a clone of the `Tag` the sibling's `tag` returns:\n{rust}"
  );
}

#[test]
fn without_the_sidecar_nothing_is_guessed() {
  let root = workspace("unpublished");
  let rust = built(&root);
  std::fs::remove_dir_all(&root).ok();
  assert!(!rust.contains("let mut s"), "{rust}");
  assert!(!rust.contains("let mut t"), "{rust}");
}
