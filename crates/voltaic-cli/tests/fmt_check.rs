//! Plan 100 criterion 3 (`docs/98 - 100 - The Signature Sidecar.md`): a sidecar
//! that disagrees with its source is `VLT0901`, reported by `voltaic fmt --check`
//! with the fix named (Industrial/voltaic#168).
//!
//! # Which files must have a sidecar
//!
//! A **stale** sidecar is `VLT0901` wherever one exists. A **missing** one is
//! `VLT0901` only for a file under a crate's `vlt/` directory, which is the
//! published API and the same convention `resolve.vlt` uses to find an upstream
//! crate's sidecars. The compiler's own `.vlt` cannot say so in a comment
//! (`no_comments.rs`), so `publishes` in `sig_command.vlt` carries the rule and
//! this file and doc 98 §10 carry the reason: `vlt-fmt.sh --check` passes some
//! 270 examples and fixtures that have no sidecar, and requiring one beside each
//! would commit that many generated files for every Lattice change to
//! regenerate. Decided by the orchestrator under the owner's delegation on
//! 2026-12-07, reversibly (#168).
//!
//! # Why the cases are built in a scratch directory
//!
//! A stale sidecar cannot be committed: `sidecars_current.rs` fails on any
//! committed `.vlt.sig` that disagrees with its source, which is the gate this
//! diagnostic extends to users. So `stale.recorded` holds the stale text and the
//! test writes it beside a copy of `stale.vlt`; `missing.vlt` is copied under a
//! `vlt/` directory with nothing beside it.

use std::path::{Path, PathBuf};
use std::process::Command;

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/fmt_check")
}

fn scratch(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-fmt-check-{}-{tag}", std::process::id()));
  std::fs::remove_dir_all(&dir).ok();
  std::fs::create_dir_all(&dir).expect("should make a scratch directory");
  dir
}

/// `voltaic fmt --check --plain <file>`: success, and stderr with the scratch
/// directory removed so the expectation does not name a temporary path.
fn check(file: &Path, root: &Path) -> (bool, String) {
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("fmt")
    .arg("--check")
    .arg("--plain")
    .arg(file)
    .output()
    .expect("should run the voltaic binary");
  let prefix = format!("{}/", root.display());
  let text = String::from_utf8_lossy(&out.stderr).replace(&prefix, "");
  (out.status.success(), text)
}

fn expect(name: &str, actual: &str) {
  let path = corpus().join(format!("{name}.stderr"));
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
  assert_eq!(
    actual, expected,
    "{name}: `fmt --check` printed something else"
  );
}

#[test]
fn a_stale_sidecar_is_vlt0901_and_names_the_fix() {
  let root = scratch("stale");
  let source = root.join("stale.vlt");
  std::fs::copy(corpus().join("stale.vlt"), &source).expect("should copy the source");
  let recorded =
    std::fs::read_to_string(corpus().join("stale.recorded")).expect("should read the stale text");
  std::fs::write(root.join("stale.vlt.sig"), recorded).expect("should write the stale sidecar");

  let (ok, said) = check(&source, &root);
  std::fs::remove_dir_all(&root).ok();
  assert!(!ok, "a stale sidecar must fail the check: {said}");
  assert!(said.contains("VLT0901"), "{said}");
  assert!(
    said.contains("voltaic fmt"),
    "the fix should be named: {said}"
  );
  expect("stale", &said);
}

#[test]
fn a_missing_sidecar_under_vlt_is_vlt0901() {
  let root = scratch("missing");
  std::fs::create_dir_all(root.join("vlt")).expect("should make vlt/");
  let source = root.join("vlt/missing.vlt");
  std::fs::copy(corpus().join("missing.vlt"), &source).expect("should copy the source");

  let (ok, said) = check(&source, &root);
  std::fs::remove_dir_all(&root).ok();
  assert!(
    !ok,
    "a crate source with no sidecar must fail the check: {said}"
  );
  expect("missing", &said);
}

/// The positive control for the scope rule: the same program outside a `vlt/`
/// directory has nothing to publish, so no sidecar is required.
#[test]
fn a_file_outside_vlt_needs_no_sidecar() {
  let root = scratch("unpublished");
  let source = root.join("unpublished.vlt");
  std::fs::copy(corpus().join("unpublished.vlt"), &source).expect("should copy the source");

  let (ok, said) = check(&source, &root);
  std::fs::remove_dir_all(&root).ok();
  assert!(ok, "an example or fixture needs no sidecar: {said}");
}

/// And the other control: a current sidecar passes, so the check compares
/// rather than refusing every sidecar it finds.
#[test]
fn a_current_sidecar_passes() {
  let root = scratch("current");
  std::fs::create_dir_all(root.join("vlt")).expect("should make vlt/");
  let source = root.join("vlt/missing.vlt");
  std::fs::copy(corpus().join("missing.vlt"), &source).expect("should copy the source");
  let wrote = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("fmt")
    .arg("--sidecars")
    .arg(&source)
    .output()
    .expect("should run the voltaic binary");
  assert!(wrote.status.success(), "fmt should write the sidecar");

  let (ok, said) = check(&source, &root);
  std::fs::remove_dir_all(&root).ok();
  assert!(ok, "a sidecar fmt just wrote is current: {said}");
}

/// #497's reproduction, `tests/ui/receiver_shadow.vlt.md`: a local `it` in a
/// member that builds a record from the receiver's fields. 3.1's formatter
/// wrote `self.items` back; `fmt` now refuses the binder with `VLT0302`
/// (doc 140 §3.6) and leaves the file as it was.
#[test]
fn fmt_refuses_a_binder_that_reuses_the_receiver() {
  let root = scratch("receiver-shadow");
  let source = root.join("receiver_shadow.vlt.md");
  let fixture = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/ui/receiver_shadow.vlt.md");
  std::fs::copy(&fixture, &source).expect("should copy the fixture");
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("fmt")
    .arg("--plain")
    .arg(&source)
    .output()
    .expect("should run the voltaic binary");
  let said = String::from_utf8_lossy(&out.stderr).to_string();
  let kept = std::fs::read_to_string(&source).expect("should read the copy");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    !out.status.success(),
    "fmt must refuse #497's shape: {said}"
  );
  assert!(said.contains("VLT0302"), "{said}");
  assert_eq!(
    kept,
    std::fs::read_to_string(&fixture).expect("should read the fixture"),
    "a refused file is left untouched"
  );
}
