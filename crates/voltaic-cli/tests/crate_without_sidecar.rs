//! Under `@!voltaic::propagate`, a call into another crate of the workspace
//! that has no `.vlt.sig` is still known to be fallible
//! (Industrial/voltaic#579).
//!
//! `tests/crate_without_sidecar/app.vlt.md` calls into `kin.vlt.md`, which is copied
//! into a scratch workspace as the crate `kin` with no sidecar beside it. The
//! driver reads `kin`'s written return types instead, so `kin::port text` and the
//! imported `first text` each get their `?`. `app.vrs` is the build. The sibling
//! module of the same crate is `sibling_without_sidecar.rs`.

use std::path::{Path, PathBuf};
use std::process::Command;

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/crate_without_sidecar")
}

fn expect(name: &str, actual: &str) {
  let path = corpus().join(name);
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&path, actual).expect("should write the expectation");
    panic!("{} rewritten; review it and run again", path.display());
  }
  let expected = std::fs::read_to_string(&path).unwrap_or_else(|e| {
    panic!(
      "{} is missing ({e}); run with VOLTAIC_UPDATE=1",
      path.display()
    )
  });
  assert_eq!(actual, expected, "{name} differs");
}

/// A workspace of two crates, `kin` and `app`, with no sidecar anywhere.
fn workspace(label: &str) -> PathBuf {
  let root = std::env::temp_dir().join(format!(
    "voltaic-crate-sidecar-{}-{label}",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  for name in ["kin", "app"] {
    let dir = root.join("crates").join(name).join("vlt");
    std::fs::create_dir_all(&dir).expect("should create the crate");
    std::fs::copy(
      corpus().join(format!("{name}.vlt.md")),
      dir.join(format!("{name}.vlt.md")),
    )
    .expect("should copy a fixture");
  }
  std::fs::copy(corpus().join("workspace.toml"), root.join("Cargo.toml"))
    .expect("should copy the manifest");
  root
}

fn built(root: &Path) -> String {
  let out = root.join("app.vrs");
  let run = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(root.join("crates/app/vlt/app.vlt.md"))
    .arg("-o")
    .arg(&out)
    .output()
    .expect("should run voltaic");
  assert!(
    run.status.success(),
    "build failed: {}",
    String::from_utf8_lossy(&run.stderr)
  );
  std::fs::read_to_string(&out).expect("should read the output")
}

#[test]
fn a_fallible_call_into_a_crate_with_no_sidecar_is_propagated() {
  let root = workspace("fallible");
  let text = built(&root);
  std::fs::remove_dir_all(&root).ok();
  expect("app.vrs", &text);
}

/// The sidecar, once it exists, is what is read: the source beside it is not
/// read a second time, and the build is the same.
#[test]
fn the_build_is_the_same_once_the_crate_has_its_sidecar() {
  let bare = workspace("bare");
  let without = built(&bare);
  std::fs::remove_dir_all(&bare).ok();
  let root = workspace("published");
  let emitted = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(["sig", "--emit"])
    .arg(root.join("crates/kin/vlt/kin.vlt.md"))
    .output()
    .expect("should run voltaic");
  assert!(
    emitted.status.success() && root.join("crates/kin/vlt/kin.vlt.md.sig").is_file(),
    "the sidecar should be written: {}",
    String::from_utf8_lossy(&emitted.stderr)
  );
  let with = built(&root);
  std::fs::remove_dir_all(&root).ok();
  assert_eq!(without, with);
}
