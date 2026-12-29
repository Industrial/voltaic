//! A build reads the interface files beside it, and refuses one it cannot (#529).
//!
//! Doc 143 §1.3 and `docs/INTERFACE.md` §3. Each case is a directory under
//! `tests/interface/` holding a `main.vlt` and a neighbour's interface file
//! stored as `<name>.vlt.sig.future`. The suffix keeps the file out of
//! `sidecars_current.rs`'s walk, which would otherwise call a version this
//! compiler does not write stale. The harness copies the case into a scratch
//! `vlt/` directory, which is what makes the files one unit, drops the suffix,
//! runs `voltaic build --plain main.vlt` there, and compares
//! stderr with `tests/interface/<case>.stderr`.
//!
//! - `newer_major`: an interface 2.0 neighbour is `VLT0908`, and the build fails
//!   rather than reading facts whose meaning may have changed.
//! - `newer_minor`: an interface 1.7 neighbour is the `VLT0909` warning naming
//!   the kinds it skipped, and the build goes on.
//!
//! `VOLTAIC_UPDATE=1` rewrites the expectations and then fails, as the other
//! corpora do.

use std::path::{Path, PathBuf};
use std::process::Command;

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/interface")
}

fn run_case(name: &str) -> (bool, String) {
  let root = Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("../../target/interface-test")
    .join(format!("{name}-{}", std::process::id()));
  let scratch = root.join("vlt");
  let _ = std::fs::remove_dir_all(&root);
  std::fs::create_dir_all(&scratch).expect("should create the scratch directory");
  for entry in std::fs::read_dir(corpus().join(name)).expect("the case exists") {
    let path = entry.expect("an entry").path();
    let file = path
      .file_name()
      .expect("a name")
      .to_string_lossy()
      .into_owned();
    let target = file.strip_suffix(".future").unwrap_or(&file).to_owned();
    std::fs::copy(&path, scratch.join(target)).expect("should copy the case");
  }
  let run = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(["build", "--plain", "main.vlt", "-o", "main.vrs"])
    .current_dir(&scratch)
    .output()
    .expect("should run voltaic build");
  let _ = std::fs::remove_dir_all(&root);
  (
    run.status.success(),
    String::from_utf8_lossy(&run.stderr).into_owned(),
  )
}

fn matches_expectation(name: &str, stderr: &str) {
  let expected = corpus().join(format!("{name}.stderr"));
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, stderr).expect("should write the expectation");
    panic!("rewrote {} — review the diff", expected.display());
  }
  let want = std::fs::read_to_string(&expected)
    .unwrap_or_else(|e| panic!("should read {}: {e}", expected.display()));
  assert_eq!(stderr, want, "{name}: stderr differs from its expectation");
}

#[test]
fn a_newer_major_interface_is_refused() {
  let (built, stderr) = run_case("newer_major");
  assert!(
    !built,
    "a build must not read an interface of a newer major:\n{stderr}"
  );
  assert!(stderr.contains("VLT0908"), "{stderr}");
  matches_expectation("newer_major", &stderr);
}

#[test]
fn a_newer_minor_interface_warns_and_builds() {
  let (built, stderr) = run_case("newer_minor");
  assert!(
    built,
    "a newer minor only adds kinds, so the build goes on:\n{stderr}"
  );
  assert!(stderr.contains("VLT0909"), "{stderr}");
  assert!(
    stderr.contains("`effect`"),
    "the warning names the skipped kind:\n{stderr}"
  );
  matches_expectation("newer_minor", &stderr);
}
