//! #514 across files (doc 141 §6.6): an argument written bare is borrowed from a
//! parameter type the callee's file publishes in its sidecar.
//!
//! The fixtures are `tests/borrow_inferred_sibling/`: `shapes.vlt.md` declares `head`
//! and `grow`, and `top.vlt.md` calls them. They are copied into a scratch workspace,
//! because the sidecar has to be written, and `top.vlt.md` is built with and without it:
//! with it the arguments are borrowed, and without it nothing says the parameters are
//! references, so they are passed as written. The generated Rust is compared with
//! `top.vrs` and `top_without.vrs` beside the fixtures; `VOLTAIC_UPDATE=1` rewrites them.

use std::path::{Path, PathBuf};
use std::process::Command;

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/borrow_inferred_sibling")
    .join(name)
}

fn built(label: &str, with_sidecar: bool) -> String {
  let root = std::env::temp_dir().join(format!(
    "voltaic-borrow-sibling-{}-{label}",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  let dir = root.join("crates/geo/vlt");
  std::fs::create_dir_all(&dir).expect("should create the scratch workspace");
  std::fs::write(root.join("Cargo.toml"), "[workspace]\n").expect("should write the manifest");
  for name in ["shapes.vlt.md", "top.vlt.md"] {
    std::fs::copy(fixture(name), dir.join(name)).expect("should copy a fixture");
  }
  if with_sidecar {
    let emitted = Command::new(env!("CARGO_BIN_EXE_voltaic"))
      .args(["sig", "--emit"])
      .arg(dir.join("shapes.vlt.md"))
      .output()
      .expect("should run voltaic");
    assert!(
      emitted.status.success(),
      "sig --emit failed: {}",
      String::from_utf8_lossy(&emitted.stderr)
    );
  }
  let out = root.join("top.vrs");
  let run = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(dir.join("top.vlt.md"))
    .arg("-o")
    .arg(&out)
    .output()
    .expect("should run voltaic");
  assert!(
    run.status.success(),
    "build failed: {}",
    String::from_utf8_lossy(&run.stderr)
  );
  let text = std::fs::read_to_string(&out).expect("should read the generated Rust");
  std::fs::remove_dir_all(&root).ok();
  text
}

fn expect(name: &str, actual: &str) {
  let path = fixture(name);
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

#[test]
fn a_sibling_s_reference_parameter_borrows_a_bare_argument() {
  expect("top.vrs", &built("sidecar", true));
}

#[test]
fn without_the_sibling_s_sidecar_the_argument_is_passed_as_written() {
  expect("top_without.vrs", &built("source", false));
}
