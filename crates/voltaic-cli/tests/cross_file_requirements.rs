//! A requirement conflict between two types declared in another file
//! (Industrial/voltaic#624, the follow-up to #46).
//!
//! `tests/cross_file_requirements/mixed.vlt` composes an effect that needs
//! `Db` with one that needs `Clock`, and both are `data` declarations of the
//! sibling `caps.vlt`. Lattice used to stop at the conflict and refuse the
//! file with `VLT0168`; it now reads the sibling's source, finds both names
//! declared as `data`, carries on as it does for two types of the file itself,
//! and writes `Eff<u32, String, Db>`, so the mismatch is rustc's to report.
//!
//! In `aliased.vlt`, `Conn` is an alias of `Db` in the sibling, so the two
//! names are one type and the program is valid. The sibling's alias is read
//! as the file's own would be, and the holes take `Db` with no conflict left.
//!
//! The fixtures are copied into a scratch workspace, with and without the
//! sibling's sidecar, since the answer comes from the source either way.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/cross_file_requirements")
    .join(name)
}

/// A one-crate workspace holding `caps.vlt` and `top`, built from `top`.
fn built(label: &str, top: &str, with_sidecar: bool) -> (Output, PathBuf) {
  let root = std::env::temp_dir().join(format!(
    "voltaic-cross-requirements-{}-{label}",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  let dir = root.join("crates/sib/vlt");
  std::fs::create_dir_all(&dir).expect("should create the workspace");
  std::fs::write(root.join("Cargo.toml"), "[workspace]\n").expect("should write the manifest");
  for name in ["caps.vlt", top] {
    std::fs::copy(fixture(name), dir.join(name)).expect("should copy a fixture");
  }
  if with_sidecar {
    let emitted = Command::new(env!("CARGO_BIN_EXE_voltaic"))
      .args(["sig", "--emit"])
      .arg(dir.join("caps.vlt"))
      .output()
      .expect("should run voltaic");
    assert!(
      emitted.status.success(),
      "sig --emit failed: {}",
      String::from_utf8_lossy(&emitted.stderr)
    );
  }
  let out = root.join("out.vrs");
  let run = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(dir.join(top))
    .arg("-o")
    .arg(&out)
    .output()
    .expect("should run voltaic");
  (run, root)
}

fn holes_are_filled(label: &str, with_sidecar: bool) {
  let (run, root) = built(label, "mixed.vlt", with_sidecar);
  assert!(
    run.status.success(),
    "build failed: {}",
    String::from_utf8_lossy(&run.stderr)
  );
  let text = std::fs::read_to_string(root.join("out.vrs")).expect("should read the output");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    text.contains("fn mixed(n: u32) -> Eff<u32, String, Db>"),
    "got:\n{text}"
  );
}

#[test]
fn a_conflict_between_two_sibling_data_types_fills_the_holes() {
  holes_are_filled("source", false);
}

#[test]
fn the_sibling_s_sidecar_does_not_change_the_answer() {
  holes_are_filled("sidecar", true);
}

#[test]
fn an_alias_in_the_sibling_is_read_as_one_type() {
  let (run, root) = built("alias", "aliased.vlt", false);
  assert!(
    run.status.success(),
    "build failed: {}",
    String::from_utf8_lossy(&run.stderr)
  );
  let text = std::fs::read_to_string(root.join("out.vrs")).expect("should read the output");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    text.contains("fn aliased(n: u32) -> Eff<u32, String, Db>"),
    "got:\n{text}"
  );
}

/// The same two types, declared in another Voltaic crate of the workspace and
/// imported by the crate's name.
#[test]
fn a_conflict_between_two_types_of_a_workspace_crate_fills_the_holes() {
  let root = std::env::temp_dir().join(format!(
    "voltaic-cross-requirements-{}-crate",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  std::fs::create_dir_all(root.join("crates/kin/vlt")).expect("should create the crate");
  std::fs::create_dir_all(root.join("crates/app/vlt")).expect("should create the crate");
  std::fs::write(root.join("Cargo.toml"), "[workspace]\n").expect("should write the manifest");
  std::fs::copy(fixture("caps.vlt"), root.join("crates/kin/vlt/caps.vlt"))
    .expect("should copy a fixture");
  let source = std::fs::read_to_string(fixture("mixed.vlt")).expect("should read the fixture");
  assert!(source.contains("import crate::caps::"));
  std::fs::write(
    root.join("crates/app/vlt/mixed.vlt"),
    source.replace("import crate::caps::", "import kin::caps::"),
  )
  .expect("should write the source");
  let out = root.join("out.vrs");
  let run = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(root.join("crates/app/vlt/mixed.vlt"))
    .arg("-o")
    .arg(&out)
    .output()
    .expect("should run voltaic");
  assert!(
    run.status.success(),
    "build failed: {}",
    String::from_utf8_lossy(&run.stderr)
  );
  let text = std::fs::read_to_string(&out).expect("should read the output");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    text.contains("fn mixed(n: u32) -> Eff<u32, String, Db>"),
    "got:\n{text}"
  );
}
