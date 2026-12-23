//! A function a file defines itself is not re-typed by a sibling module's
//! published function of the same name (Industrial/voltaic#606).
//!
//! `tests/shadowed_sibling_name/other.vlt.md` publishes `argument` as
//! fallible, and `mine.vlt.md` defines its own `argument` returning a plain
//! value. Under `@!voltaic::propagate` the call in `mine.vlt.md` must stay
//! plain: the sibling's signature belongs to the sibling's `argument`.

use std::path::{Path, PathBuf};
use std::process::Command;

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/shadowed_sibling_name")
    .join(name)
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

#[test]
fn a_local_definition_is_not_made_fallible_by_a_sibling_of_the_same_name() {
  let root = std::env::temp_dir().join(format!("voltaic-shadowed-sibling-{}", std::process::id()));
  std::fs::remove_dir_all(&root).ok();
  std::fs::create_dir_all(root.join("crates/pair/vlt")).expect("should create the workspace");
  std::fs::write(root.join("Cargo.toml"), "[workspace]\n").expect("should write the manifest");
  for name in ["other.vlt.md", "mine.vlt.md"] {
    std::fs::copy(fixture(name), root.join("crates/pair/vlt").join(name))
      .expect("should copy a fixture");
  }
  assert!(
    voltaic(&[Path::new("fmt"), &root.join("crates/pair/vlt/other.vlt.md")]),
    "`voltaic fmt` should write the sidecar"
  );
  let out = root.join("mine.vrs");
  assert!(
    voltaic(&[
      Path::new("build"),
      &root.join("crates/pair/vlt/mine.vlt.md"),
      Path::new("-o"),
      &out
    ]),
    "mine.vlt.md should transpile"
  );
  let rust = std::fs::read_to_string(&out).expect("should read the generated Rust");
  std::fs::remove_dir_all(&root).ok();
  assert!(rust.contains("let n = argument(s);"), "got:\n{rust}");
  assert!(!rust.contains("argument(s)?"), "got:\n{rust}");
}
