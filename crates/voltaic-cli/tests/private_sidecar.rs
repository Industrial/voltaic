//! A private function in another crate's sidecar does not decide how a
//! same-named function of this crate is called (#685).
//!
//! The upstream crate has a private `built` returning an `Option`, and its
//! sidecar lists it. The dependant imports only `thing` from it, and calls its
//! own `built`, which returns a `Result`, under `@!voltaic::propagate`.
//! `resolve.vlt.md`'s `upstream` took every bare name in an imported crate's
//! sidecars, so the private `Option` shape shadowed the dependant's own and the
//! `?` was dropped. Only the names the file imports from that crate are taken
//! now.
//!
//! The sources are the files under `tests/private_sidecar/`; the test copies
//! them into a scratch workspace under `target/`, since `workspace_above` needs
//! a `Cargo.toml` and a `crates/` beside it, and emits the sidecars there.

use std::path::{Path, PathBuf};
use std::process::Command;

fn repo_root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .parent()
    .and_then(Path::parent)
    .expect("the crate sits two levels below the repository root")
    .to_path_buf()
}

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/private_sidecar")
    .join(name)
}

fn copy(from: &str, to: &Path) {
  std::fs::copy(fixture(from), to)
    .unwrap_or_else(|e| panic!("should copy {from} to {}: {e}", to.display()));
}

fn write(path: &Path, text: &str) {
  std::fs::write(path, text).unwrap_or_else(|e| panic!("should write {}: {e}", path.display()));
}

fn voltaic(args: &[&Path], first: &str) {
  let out = Command::new(repo_root().join("target/debug/voltaic"))
    .arg(first)
    .args(args)
    .output()
    .expect("voltaic should run");
  assert!(
    out.status.success(),
    "voltaic {first} should succeed:\n{}",
    String::from_utf8_lossy(&out.stderr)
  );
}

#[test]
fn a_private_upstream_name_does_not_shadow_an_own_function() {
  let root = repo_root().join("target/private-sidecar");
  let _ = std::fs::remove_dir_all(&root);
  let up = root.join("crates/upcrate");
  let down = root.join("crates/downcrate");
  for dir in [up.join("vlt"), down.join("vlt")] {
    std::fs::create_dir_all(&dir).expect("should create the scratch workspace");
  }
  write(&root.join("Cargo.toml"), "[workspace]\n");
  write(
    &up.join("Cargo.toml"),
    "[package]\nname = \"upcrate\"\nversion = \"0.1.0\"\nedition = \"2024\"\n",
  );
  write(
    &down.join("Cargo.toml"),
    "[package]\nname = \"downcrate\"\nversion = \"0.1.0\"\nedition = \"2024\"\n\n[dependencies]\nupcrate = { path = \"../upcrate\" }\n",
  );
  let helpers = up.join("vlt/helpers.vlt.md");
  let sig = down.join("vlt/sig.vlt.md");
  let caller = down.join("vlt/gen.vlt.md");
  copy("upcrate/helpers.vlt.md", &helpers);
  copy("downcrate/sig.vlt.md", &sig);
  copy("downcrate/gen.vlt.md", &caller);

  let out = Command::new(repo_root().join("target/debug/voltaic"))
    .args(["sig", "--emit"])
    .arg(&helpers)
    .arg(&sig)
    .output()
    .expect("voltaic should run");
  assert!(out.status.success(), "the sidecars should be emitted");
  let published =
    std::fs::read_to_string(up.join("vlt/helpers.vlt.md.sig")).expect("should read the sidecar");
  assert!(
    published.contains("built :"),
    "the private helper is in the upstream sidecar:\n{published}"
  );

  voltaic(&[&caller], "build");
  let rust =
    std::fs::read_to_string(caller.with_file_name("gen.vrs")).expect("should read the Rust");
  assert!(
    rust.contains("let out = built(s)?;"),
    "the dependant's own fallible `built` keeps its `?`:\n{rust}"
  );
}
