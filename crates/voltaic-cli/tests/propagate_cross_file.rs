//! #332 PR 2b: under `#![voltaic::propagate]`, a call to a function that
//! another file or another crate declares `-> Result<..>` or `-> Option<..>`
//! is known to be fallible from that file's `.vlt.sig`, so its use as a value
//! propagates (doc 95 section 1.3). `~` keeps the Result.
//!
//! The fixtures are `tests/propagate_cross_file/`: `lib.vlt.md` declares the
//! functions, `near.vlt.md` calls them from the same crate and `far.vlt.md` from
//! another. They are copied into a scratch workspace, because the sidecar has
//! to be written.

use std::path::{Path, PathBuf};
use std::process::Command;

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/propagate_cross_file")
    .join(name)
}

fn workspace(label: &str) -> PathBuf {
  let root = std::env::temp_dir().join(format!(
    "voltaic-propagate-cross-file-{}-{label}",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  for dir in ["crates/geo/vlt", "crates/user/vlt"] {
    std::fs::create_dir_all(root.join(dir)).expect("should create the scratch workspace");
  }
  std::fs::write(root.join("Cargo.toml"), "[workspace]\n").expect("should write the manifest");
  for (name, dir) in [
    ("lib.vlt.md", "crates/geo/vlt"),
    ("near.vlt.md", "crates/geo/vlt"),
    ("far.vlt.md", "crates/user/vlt"),
  ] {
    std::fs::copy(fixture(name), root.join(dir).join(name)).expect("should copy a fixture");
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

fn built(root: &Path, source: &str) -> String {
  assert!(
    voltaic(&[
      Path::new("fmt"),
      Path::new("--sidecars"),
      &root.join("crates/geo/vlt/lib.vlt.md")
    ]),
    "`voltaic fmt` should write the sidecar"
  );
  let out = root.join(format!("{}.vrs", source.replace('/', "_")));
  assert!(
    voltaic(&[
      Path::new("build"),
      &root.join(source),
      Path::new("-o"),
      &out
    ]),
    "{source} should transpile"
  );
  std::fs::read_to_string(&out).expect("should read the generated Rust")
}

#[test]
fn a_result_function_of_another_file_propagates() {
  let root = workspace("near");
  let rust = built(&root, "crates/geo/vlt/near.vlt.md");
  std::fs::remove_dir_all(&root).ok();
  assert!(rust.contains("parse_num(a)?"), "{rust}");
  assert!(rust.contains("first_char(a)?"), "{rust}");
  assert!(!rust.contains("voltaic::propagate"), "{rust}");
}

#[test]
fn a_tilde_keeps_the_result_of_another_file() {
  let root = workspace("kept");
  let rust = built(&root, "crates/geo/vlt/near.vlt.md");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    rust.contains("let r = parse_num(a);"),
    "`~` should keep the Result and leave no `~` behind:\n{rust}"
  );
}

#[test]
fn a_result_function_of_another_crate_propagates() {
  let root = workspace("far");
  let rust = built(&root, "crates/user/vlt/far.vlt.md");
  std::fs::remove_dir_all(&root).ok();
  assert!(rust.contains("parse_num(a)?"), "{rust}");
}
