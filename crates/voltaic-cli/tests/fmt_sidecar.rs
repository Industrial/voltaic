//! #568: `voltaic fmt --existing-sidecars`, which `vlt-fmt.sh` passes, writes a
//! sidecar only where one already exists, so formatting the repository's
//! fixtures leaves no untracked `.vlt.sig` behind. Plain `fmt` still writes one
//! per file, which `cross_crate.rs` relies on.

use std::path::{Path, PathBuf};
use std::process::Command;

fn scratch(name: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-fmt-sidecar-{name}-{}", std::process::id()));
  std::fs::remove_dir_all(&dir).ok();
  std::fs::create_dir_all(&dir).expect("should make a scratch directory");
  let fixture = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/fmt_sidecar/plain.vlt");
  std::fs::copy(&fixture, dir.join("plain.vlt")).expect("should copy the fixture");
  dir
}

fn format(dir: &Path, flags: &[&str]) {
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("fmt")
    .args(flags)
    .arg(dir.join("plain.vlt"))
    .output()
    .expect("should run the voltaic binary");
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
}

#[test]
fn plain_fmt_writes_a_sidecar() {
  let dir = scratch("plain");
  format(&dir, &[]);
  assert!(dir.join("plain.vlt.sig").exists());
  std::fs::remove_dir_all(&dir).ok();
}

#[test]
fn existing_sidecars_writes_none_where_there_is_none() {
  let dir = scratch("none");
  format(&dir, &["--existing-sidecars"]);
  assert!(!dir.join("plain.vlt.sig").exists());
  std::fs::remove_dir_all(&dir).ok();
}

#[test]
fn existing_sidecars_refreshes_one_that_is_there() {
  let dir = scratch("refresh");
  std::fs::write(dir.join("plain.vlt.sig"), "").expect("should write a stale sidecar");
  format(&dir, &["--existing-sidecars"]);
  let text = std::fs::read_to_string(dir.join("plain.vlt.sig")).expect("should read it");
  assert!(text.contains("twice"), "{text}");
  std::fs::remove_dir_all(&dir).ok();
}
