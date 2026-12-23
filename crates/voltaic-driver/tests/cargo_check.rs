//! The Cargo-project variant of the check loop's rustc pass (#571).
//!
//! `docs/109 - 111 - The Query Layer.md` §5.4. A `.vlt` that a crate's build
//! script compiles with `voltaic_driver::compile_dir` is checked by running
//! `cargo check --message-format=short` in that crate, and only the messages
//! whose generated file maps back to this `.vlt` are kept, remapped onto it.
//! Anything else keeps the bare `rustc --emit=metadata` pass.
//!
//! cargo itself is replaced by `tests/cargo_check/fake-cargo.sh`, through the
//! `CARGO` variable, so the test needs no network and no second build of the
//! compiler: what is under test is which messages the pass keeps and where they
//! land, not cargo. The environment is process-wide, so every case runs inside
//! one test, in order.

use std::path::{Path, PathBuf};

use voltaic_driver::{RustcPass, cargo_project, compile_dir, provisional};

struct Scratch(PathBuf);

impl Drop for Scratch {
  fn drop(&mut self) {
    std::fs::remove_dir_all(&self.0).ok();
  }
}

fn fixture() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/cargo_check")
}

fn copy_tree(from: &Path, to: &Path) {
  std::fs::create_dir_all(to).expect("should create a directory");
  for entry in std::fs::read_dir(from).expect("should read the fixture") {
    let path = entry.expect("should read an entry").path();
    let target = to.join(path.file_name().expect("a name"));
    if path.is_dir() {
      copy_tree(&path, &target);
    } else {
      std::fs::copy(&path, &target).expect("should copy the fixture");
    }
  }
}

/// The fixture project, with its manifest put in place. It is `project.toml`
/// in the tree so that nothing scanning this repository takes it for a crate.
fn project(tag: &str) -> Scratch {
  let root = std::env::temp_dir().join(format!("voltaic-cargo-check-{tag}-{}", std::process::id()));
  std::fs::remove_dir_all(&root).ok();
  copy_tree(&fixture().join("project"), &root);
  std::fs::rename(root.join("project.toml"), root.join("Cargo.toml"))
    .expect("should put the manifest in place");
  Scratch(
    root
      .canonicalize()
      .expect("should resolve the scratch directory"),
  )
}

fn set(key: &str, value: impl AsRef<std::ffi::OsStr>) {
  // SAFETY: this binary runs one test, so no other thread reads the environment.
  unsafe { std::env::set_var(key, value) };
}

fn run(source: &Path) -> Result<voltaic_driver::CheckOutcome, String> {
  let text = voltaic_lexer::voltaic_text(
    source,
    std::fs::read_to_string(source).expect("should read the source"),
  );
  let mut pass = RustcPass::start_warm(provisional(source, &text))?;
  assert!(pass.is_cargo(), "a build-script crate gets the cargo pass");
  assert_eq!(pass.label(), "cargo check");
  pass.wait()
}

#[test]
fn a_build_script_crate_is_checked_by_cargo_and_keeps_only_its_own_messages() {
  let scratch = project("own");
  let root = &scratch.0;
  let source = root.join("src/app.vlt.md");
  compile_dir(&root.join("src"), &root.join("out")).expect("the fixture should compile");
  assert_eq!(cargo_project(&source).as_deref(), Some(root.as_path()));

  let log = root.join("cargo.log");
  set("CARGO", fixture().join("fake-cargo.sh"));
  set("FAKE_CARGO_LOG", &log);

  let generated = root.join("out/app.rs");
  let body_line = 1
    + std::fs::read_to_string(&generated)
      .expect("the fixture should have been generated")
      .lines()
      .position(|l| l.contains("x * 2"))
      .expect("the generated body");
  set(
    "FAKE_CARGO_STDERR",
    format!(
      "{}:{body_line}:5: error[E0308]: mismatched types\nsrc/main.rs:1:1: warning: unused import",
      generated.display()
    ),
  );
  set("FAKE_CARGO_STATUS", "101");
  let outcome = run(&source).expect("cargo should answer");
  assert!(outcome.failed, "an error in this file fails it");
  assert_eq!(outcome.diagnostics.len(), 1, "{:?}", outcome.diagnostics);
  let found = &outcome.diagnostics[0];
  assert_eq!(found.code.text(), "E0308");
  assert_eq!(found.path, source.display().to_string());
  let text = std::fs::read_to_string(&source).expect("should read the source");
  let line_start = text.find("double x").expect("the fixture's second line");
  assert!(
    found.span.0 >= line_start,
    "remapped onto the .vlt's body: {found:?}"
  );
  let called = std::fs::read_to_string(&log).expect("the fake cargo should log");
  assert!(
    called.starts_with(&format!("{} check --message-format=short", root.display())),
    "{called}"
  );

  set("FAKE_CARGO_STDERR", "");
  set("FAKE_CARGO_STATUS", "0");
  let clean = run(&source).expect("cargo should answer");
  assert!(!clean.failed && clean.diagnostics.is_empty(), "{clean:?}");

  set(
    "FAKE_CARGO_STDERR",
    "src/main.rs:1:1: error[E0425]: cannot find value `x` in this scope",
  );
  set("FAKE_CARGO_STATUS", "101");
  let elsewhere = run(&source).expect("cargo should answer");
  assert!(
    !elsewhere.failed && elsewhere.diagnostics.is_empty(),
    "another file's error is not this file's: {elsewhere:?}"
  );

  set(
    "FAKE_CARGO_STDERR",
    "error: failed to run custom build command",
  );
  let broken = run(&source);
  assert!(
    broken.is_err_and(|e| e.contains("cargo check failed")),
    "a cargo that names no file cannot answer for this one"
  );

  set("VOLTAIC_CHECK_CARGO", "0");
  assert_eq!(
    cargo_project(&source),
    None,
    "the variable turns the pass off"
  );
  set("VOLTAIC_CHECK_CARGO", "1");

  let lone = std::env::temp_dir().join(format!(
    "voltaic-cargo-check-lone-{}.vlt.md",
    std::process::id()
  ));
  std::fs::copy(&source, &lone).expect("should copy the source");
  assert_eq!(
    cargo_project(&lone),
    None,
    "a file outside a project keeps rustc"
  );
  std::fs::remove_file(&lone).ok();
}
