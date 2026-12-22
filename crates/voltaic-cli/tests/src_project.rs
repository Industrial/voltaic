//! A two-file project under `src/`, the layout `voltaic new` creates.
//!
//! Industrial/voltaic#647. A file's `import crate::…` is resolved against the
//! crate's other `.vlt` files, and the driver found those only under a
//! directory named `vlt`, which is this repository's own layout. Under a
//! project's `src/` nothing was found, so an imported function that takes
//! nothing stayed a value (`let mut inv = empty;`) and a member declared in a
//! sibling file had no type for `else` to read (`VLT0704`).
//!
//! The fixture is `tests/src_project/src/`. The test copies it beside a
//! `Cargo.toml`, since that file is what marks `src/` as a crate's source
//! root, compiles it with `compile_dir` the way a build script does, and
//! builds and runs the result with `rustc`. Cargo is not involved: the claim
//! is about how the driver resolves siblings, and `new_project.rs` already
//! covers the build script under real Cargo.

mod support;

use std::path::{Path, PathBuf};
use std::process::Command;

fn fixture() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/src_project")
}

/// The fixture's `src/`, copied into a fresh crate directory.
fn project(test: &str) -> PathBuf {
  let dir = Path::new(env!("CARGO_TARGET_TMPDIR"))
    .join("src_project")
    .join(test);
  if dir.exists() {
    std::fs::remove_dir_all(&dir).expect("should clear the scratch directory");
  }
  std::fs::create_dir_all(dir.join("src")).expect("should create the scratch directory");
  std::fs::write(
    dir.join("Cargo.toml"),
    "[package]\nname = \"inventory\"\nversion = \"0.1.0\"\nedition = \"2024\"\n",
  )
  .expect("should write the manifest");
  for entry in std::fs::read_dir(fixture().join("src")).expect("should read the fixture") {
    let path = entry.expect("should read a fixture entry").path();
    let name = path.file_name().expect("a file has a name");
    std::fs::copy(&path, dir.join("src").join(name)).expect("should copy the fixture file");
  }
  dir
}

fn compiled(dir: &Path) -> PathBuf {
  let out = dir.join("out");
  if let Err(diagnostics) = voltaic_driver::compile_dir(&dir.join("src"), &out) {
    panic!(
      "the project should compile:\n{}",
      voltaic_diag::render(&diagnostics, false)
    );
  }
  out
}

#[test]
fn a_bare_imported_function_that_takes_nothing_is_a_call() {
  let dir = project("call");
  let out = compiled(&dir);
  let app = std::fs::read_to_string(out.join("app.rs")).expect("should read app.rs");
  assert!(
    app.contains("let mut inv = empty();"),
    "`mut inv = empty` should call the imported `empty`:\n{app}"
  );
}

#[test]
fn the_project_builds_and_prints_its_expectation() {
  if support::skip_without_rustc("the_project_builds_and_prints_its_expectation") {
    return;
  }
  let dir = project("runs");
  let out = compiled(&dir);
  let binary = dir.join("inventory");
  let built = Command::new(support::rustc())
    .arg("--edition")
    .arg("2024")
    .arg(dir.join("src/main.rs"))
    .arg("-o")
    .arg(&binary)
    .env("OUT_DIR", &out)
    .output()
    .expect("should run rustc");
  assert!(
    built.status.success(),
    "rustc should accept the generated project:\n{}",
    String::from_utf8_lossy(&built.stderr)
  );
  let ran = Command::new(&binary)
    .output()
    .expect("should run the program");
  assert!(ran.status.success(), "the program should exit zero");
  let printed = String::from_utf8_lossy(&ran.stdout).into_owned();

  let expected_path = fixture().join("run.stdout");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected_path, &printed).expect("should write the expectation");
    panic!("rewrote run.stdout; review the diff rather than absorbing it");
  }
  let expected = std::fs::read_to_string(&expected_path).expect("should read run.stdout");
  assert_eq!(printed, expected);
}
