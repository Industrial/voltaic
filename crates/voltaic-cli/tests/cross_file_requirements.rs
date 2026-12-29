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
//! `signed.vlt` and `conflicting.vlt` import their effectful functions from
//! the sibling `effects.vlt`, whose sidecar is the only place their types are
//! stated, and `pathed.vlt` names the requirement types by path with no
//! `import`. `voltaic sig` prints what the build fills.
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

/// A one-crate workspace holding `caps.vlt` and `effects.vlt`, with the sidecar
/// of `effects.vlt` emitted, built from `top`; and what `voltaic sig` prints
/// for `top`.
fn built_beside_effects(label: &str, top: &str) -> (Output, String, Output) {
  let root = std::env::temp_dir().join(format!(
    "voltaic-cross-requirements-{}-{label}",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  let dir = root.join("crates/sib/vlt");
  std::fs::create_dir_all(&dir).expect("should create the workspace");
  std::fs::write(root.join("Cargo.toml"), "[workspace]\n").expect("should write the manifest");
  for name in ["caps.vlt", "effects.vlt", top] {
    std::fs::copy(fixture(name), dir.join(name)).expect("should copy a fixture");
  }
  let emitted = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(["sig", "--emit"])
    .arg(dir.join("effects.vlt"))
    .output()
    .expect("should run voltaic");
  assert!(
    emitted.status.success(),
    "sig --emit failed: {}",
    String::from_utf8_lossy(&emitted.stderr)
  );
  let out = root.join("out.vrs");
  let run = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(dir.join(top))
    .arg("-o")
    .arg(&out)
    .output()
    .expect("should run voltaic");
  let text = std::fs::read_to_string(&out).unwrap_or_default();
  let sig = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("sig")
    .arg(dir.join(top))
    .output()
    .expect("should run voltaic");
  std::fs::remove_dir_all(&root).ok();
  (run, text, sig)
}

/// `and_then` and `load` are imported, and their signatures are only in the
/// sibling's sidecar; Lattice reads them there and fills the holes.
#[test]
fn a_sibling_s_published_signatures_fill_the_holes() {
  let (run, text, sig) = built_beside_effects("signed", "signed.vlt");
  assert!(
    run.status.success(),
    "build failed: {}",
    String::from_utf8_lossy(&run.stderr)
  );
  assert!(
    text.contains("fn twice(n: u32) -> Eff<u32, String, Db>"),
    "got:\n{text}"
  );
  let printed = String::from_utf8_lossy(&sig.stdout);
  assert!(
    printed.contains("twice : u32 -> Eff<u32, String, Db>"),
    "voltaic sig printed:\n{printed}"
  );
}

/// A requirement conflict between functions whose signatures are in the
/// sibling: the holes take what does unify, and rustc reports the rest.
#[test]
fn a_conflict_between_two_sibling_signatures_fills_the_holes() {
  let (run, text, _) = built_beside_effects("conflicting", "conflicting.vlt");
  assert!(
    run.status.success(),
    "build failed: {}",
    String::from_utf8_lossy(&run.stderr)
  );
  assert!(
    text.contains("fn mixed(n: u32) -> Eff<u32, String, Db>"),
    "got:\n{text}"
  );
}

/// The two requirement types written by their path, with no `import`.
#[test]
fn a_conflict_between_two_types_written_by_path_fills_the_holes() {
  let (run, root) = built("pathed", "pathed.vlt", false);
  assert!(
    run.status.success(),
    "build failed: {}",
    String::from_utf8_lossy(&run.stderr)
  );
  let text = std::fs::read_to_string(root.join("out.vrs")).expect("should read the output");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    text.contains("fn pathed(n: u32) -> Eff<u32, String, crate::caps::Db>"),
    "got:\n{text}"
  );
}

/// `voltaic sig` prints what the build fills, not the first solve's holes.
#[test]
fn voltaic_sig_prints_the_holes_the_build_fills() {
  let root = std::env::temp_dir().join(format!(
    "voltaic-cross-requirements-{}-sig",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  let dir = root.join("crates/sib/vlt");
  std::fs::create_dir_all(&dir).expect("should create the workspace");
  std::fs::write(root.join("Cargo.toml"), "[workspace]\n").expect("should write the manifest");
  for name in ["caps.vlt", "mixed.vlt"] {
    std::fs::copy(fixture(name), dir.join(name)).expect("should copy a fixture");
  }
  let sig = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("sig")
    .arg(dir.join("mixed.vlt"))
    .output()
    .expect("should run voltaic");
  std::fs::remove_dir_all(&root).ok();
  let printed = String::from_utf8_lossy(&sig.stdout);
  assert!(
    printed.contains("mixed : u32 -> Eff<u32, String, Db>"),
    "voltaic sig printed:\n{printed}"
  );
}
