//! A sibling module with no `.vlt.sig` is still read (Industrial/voltaic#578,
//! #579).
//!
//! `tests/sibling_without_sidecar/top.vlt.md` imports `shape` and `risky` from
//! `sib.vlt.md`, which has no sidecar. `shape (&a) $ &b` is one call and a call to
//! `risky` under `@!voltaic::propagate` gets its `?`. The fixtures are copied
//! into a scratch workspace so that no sidecar sits beside them.

use std::path::{Path, PathBuf};
use std::process::Command;

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/sibling_without_sidecar")
    .join(name)
}

fn generated(label: &str) -> String {
  let root = std::env::temp_dir().join(format!(
    "voltaic-sibling-sidecar-{}-{label}",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  std::fs::create_dir_all(root.join("crates/sib/vlt")).expect("should create the workspace");
  std::fs::write(root.join("Cargo.toml"), "[workspace]\n").expect("should write the manifest");
  for name in ["sib.vlt.md", "top.vlt.md"] {
    std::fs::copy(fixture(name), root.join("crates/sib/vlt").join(name))
      .expect("should copy a fixture");
  }
  let out = root.join("top.vrs");
  let run = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(root.join("crates/sib/vlt/top.vlt.md"))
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
  text
}

#[test]
fn a_dollar_application_of_a_sibling_function_is_one_call() {
  let text = generated("dollar");
  assert!(text.contains("shape(&a, &b)"), "got:\n{text}");
}

#[test]
fn a_fallible_call_into_a_sibling_module_is_propagated() {
  let text = generated("fallible");
  assert!(text.contains("risky(total)?"), "got:\n{text}");
}

/// The same scratch workspace for two named fixtures, built from the second.
fn generated_from(label: &str, lib: &str, top: &str) -> String {
  let root = std::env::temp_dir().join(format!(
    "voltaic-sibling-sidecar-{}-{label}",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  std::fs::create_dir_all(root.join("crates/sib/vlt")).expect("should create the workspace");
  std::fs::write(root.join("Cargo.toml"), "[workspace]\n").expect("should write the manifest");
  for name in [lib, top] {
    std::fs::copy(fixture(name), root.join("crates/sib/vlt").join(name))
      .expect("should copy a fixture");
  }
  let out = root.join("out.vrs");
  let run = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(root.join("crates/sib/vlt").join(top))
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
  text
}

/// `else` on a member of a type declared in a sibling file with no sidecar
/// (Industrial/voltaic#651): the member's written `Result` or `Option` is read
/// from the sibling's source, as its sidecar would have given it.
#[test]
fn else_discharges_a_member_of_a_sibling_with_no_sidecar() {
  let text = generated_from("member", "ledger.vlt", "reader.vlt");
  assert!(text.contains("book.at(9).unwrap_or(0)"), "got:\n{text}");
  assert!(text.contains("book.top().unwrap_or(1)"), "got:\n{text}");
  assert!(
    text.contains("book.at(0).unwrap_or_else(|e| e.len() as u32)"),
    "got:\n{text}"
  );
}
