//! A caller in another file learns a function's postcondition from the
//! callee's `.vlt.sig` (Industrial/voltaic#555, doc 95 §10.19).
//!
//! `tests/cross_file_contract/bank.vlt.md` publishes
//! `withdraw ensures result <= balance`; `teller.vlt.md` imports `withdraw`,
//! binds `left = withdraw total cost` and passes `left` to a function that
//! requires `n <= b`. With the sidecar the call is proved; without it nothing
//! is known about `left`, and the same call is `VLT0803`.
//!
//! The fixtures are copied into a scratch workspace, because a sidecar has to
//! be written and deleted. The refinement stage needs Z3 (`VOLTAIC_SOLVER`, or
//! `z3` on `PATH`), as `refine.rs` does.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/cross_file_contract")
    .join(name)
}

fn workspace(label: &str) -> PathBuf {
  let root = std::env::temp_dir().join(format!(
    "voltaic-cross-file-contract-{}-{label}",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  std::fs::create_dir_all(root.join("crates/bank/vlt")).expect("should create the workspace");
  std::fs::write(root.join("Cargo.toml"), "[workspace]\n").expect("should write the manifest");
  for name in ["bank.vlt.md", "teller.vlt.md"] {
    std::fs::copy(fixture(name), root.join("crates/bank/vlt").join(name))
      .expect("should copy a fixture");
  }
  root
}

fn voltaic(args: &[&Path]) -> Output {
  let mut command = Command::new(env!("CARGO_BIN_EXE_voltaic"));
  for arg in args {
    command.arg(arg);
  }
  command.output().expect("should run voltaic")
}

fn build_teller(root: &Path) -> Output {
  voltaic(&[
    Path::new("build"),
    &root.join("crates/bank/vlt/teller.vlt.md"),
    Path::new("-o"),
    &root.join("teller.vrs"),
  ])
}

#[test]
fn the_sidecar_publishes_the_postcondition() {
  let root = workspace("published");
  let sig = voltaic(&[
    Path::new("sig"),
    Path::new("--emit"),
    &root.join("crates/bank/vlt/bank.vlt.md"),
  ]);
  assert!(sig.status.success(), "{sig:?}");
  let sidecar = std::fs::read_to_string(root.join("crates/bank/vlt/bank.vlt.md.sig"))
    .expect("the sidecar should exist");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    sidecar.contains("withdraw ensures result <= balance\n"),
    "{sidecar}"
  );
}

#[test]
fn a_caller_in_another_file_learns_the_postcondition() {
  let root = workspace("learned");
  let sig = voltaic(&[
    Path::new("sig"),
    Path::new("--emit"),
    &root.join("crates/bank/vlt/bank.vlt.md"),
  ]);
  assert!(sig.status.success(), "{sig:?}");
  let built = build_teller(&root);
  std::fs::remove_dir_all(&root).ok();
  assert!(
    built.status.success(),
    "the call should be proved from the published postcondition:\n{}",
    String::from_utf8_lossy(&built.stderr)
  );
}

#[test]
fn without_the_sidecar_nothing_is_learned() {
  let root = workspace("unpublished");
  let built = build_teller(&root);
  std::fs::remove_dir_all(&root).ok();
  let stderr = String::from_utf8_lossy(&built.stderr);
  assert!(!built.status.success(), "{stderr}");
  assert!(stderr.contains("VLT0803"), "{stderr}");
}
