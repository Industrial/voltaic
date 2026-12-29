//! Every feature works across files and crates (Industrial/voltaic#530), and an
//! `instance` may live in any file (#523's cross-file remainder; the owner's
//! ruling of 2026-12-28, doc 138 Q20, which lifts *an instance sits in its
//! class's file*).
//!
//! # The fixture
//!
//! `tests/cross_file_features/` is a two-crate workspace. Each feature is
//! declared in one file of `up` and used from another file of `up` (the
//! two-file case) and from `down` (the two-crate case):
//!
//! | feature | declared | used in `up` | used in `down` |
//! |---|---|---|---|
//! | a Voltaic class, members signed from its sidecar | `shape` | `square`, `uses` | `main` |
//! | a top-level class block for a type the file does not declare | | `uses` (`Shape u32`) | `main` (`Label Square`) |
//! | a constructor-class instance away from its class | `monad` | `result_monad` | `main`, through `result_monad` |
//! | a state-indexed literal | `door` | `uses` | `main` |
//! | `@derive … via` a wrapper of another file | `wrap` | `uses` | `main` |
//! | units of measure, with arithmetic between them | `measure` | `uses` | `main` |
//! | a function over an open record | `named` | `uses` (`Pet`) | `main` (`City`) |
//!
//! `refused/` is not part of the workspace: one test copies its file into `up`
//! to show that a dimension no file declares is refused.
//!
//! Its manifests are stored as `workspace.toml` and `crate.toml`, as
//! `cargo_check.rs`'s are, so nothing scanning this repository takes the
//! fixture for a crate; every test copies it under `target/` first and runs
//! `voltaic gen --workspace`, which writes each sidecar before it generates.

mod support;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn repo_root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .parent()
    .and_then(Path::parent)
    .expect("the crate sits two levels below the repository root")
    .to_path_buf()
}

fn fixture() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/cross_file_features")
}

fn copy_tree(from: &Path, to: &Path) {
  std::fs::create_dir_all(to).expect("should create a directory");
  for entry in std::fs::read_dir(from).expect("should read a fixture directory") {
    let path = entry.expect("should read an entry").path();
    let name = path.file_name().expect("a name");
    let target = if name == "workspace.toml" || name == "crate.toml" {
      to.join("Cargo.toml")
    } else {
      to.join(name)
    };
    if path.is_dir() {
      copy_tree(&path, &target);
    } else {
      std::fs::copy(&path, &target).expect("should copy a fixture");
    }
  }
}

/// Run a toolchain command with cargo's and rustc's inherited environment
/// removed, then pointed at a toolchain verified to run, as `cargo_check.rs`
/// does.
fn clean(mut command: Command, cwd: &Path) -> Output {
  command.current_dir(cwd);
  for (key, _) in std::env::vars_os() {
    let name = key.to_string_lossy();
    if name.starts_with("CARGO") || name.starts_with("RUST") {
      command.env_remove(&key);
    }
  }
  command.env("RUSTC", support::rustc());
  if let Some(cargo) = support::cargo_path() {
    command.env("CARGO", cargo);
  }
  command.output().expect("should run the command")
}

fn stderr(out: &Output) -> String {
  String::from_utf8_lossy(&out.stderr).to_string()
}

/// The fixture workspace, copied and generated. `gen` runs twice: its first
/// pass writes the sidecars in file order, so a file read before the one it
/// imports from is settled by the second.
fn generated(label: &str) -> PathBuf {
  let root = repo_root()
    .join("target/cross-file-features")
    .join(format!("{label}-{}", std::process::id()));
  let _ = std::fs::remove_dir_all(&root);
  copy_tree(&fixture(), &root);
  for _ in 0..2 {
    let mut command = Command::new(env!("CARGO_BIN_EXE_voltaic"));
    command.args(["gen", "--workspace"]);
    let out = clean(command, &root);
    assert!(
      out.status.success(),
      "gen --workspace should succeed:\n{}",
      stderr(&out)
    );
  }
  root
}

fn rust(root: &Path, file: &str) -> String {
  std::fs::read_to_string(root.join(file))
    .unwrap_or_else(|e| panic!("should read the generated {file}: {e}"))
}

/// The acceptance criterion: both crates build, and `down` prints what the
/// expectation beside the fixture says, which exercises every feature from
/// each side of a file and a crate boundary.
#[test]
fn every_feature_builds_and_runs_across_files_and_crates() {
  let name = "every_feature_builds_and_runs_across_files_and_crates";
  if support::skip_without_rustc(name) || support::skip_without_cargo(name) {
    return;
  }
  let root = generated("run");
  let cargo = support::cargo_path().expect("checked above");
  let mut command = Command::new(cargo);
  command.args(["run", "-q", "--offline", "-p", "down"]);
  let out = clean(command, &root);
  let expected = std::fs::read_to_string(fixture().join("down.stdout"))
    .expect("the expectation sits beside the fixture");
  let printed = String::from_utf8_lossy(&out.stdout).to_string();
  let _ = std::fs::remove_dir_all(&root);
  assert!(
    out.status.success(),
    "down should build and run:\n{}",
    stderr(&out)
  );
  assert_eq!(printed, expected);
}

/// A class block under its type for a class of another file writes no
/// signature, and its members land in the class's impl with the published
/// signature, not an inherent one inferred alone.
#[test]
fn a_class_block_for_a_class_of_another_file_takes_its_signatures() {
  let root = generated("block");
  let square = rust(&root, "crates/up/src/square.rs");
  let main = rust(&root, "crates/down/src/main.rs");
  let _ = std::fs::remove_dir_all(&root);
  for (file, text, ty) in [("square", &square, "Square"), ("main", &main, "Circle")] {
    assert!(
      text.contains(&format!("impl Shape for {ty}")),
      "{file}: the members should attach to the class:\n{text}"
    );
    assert!(
      text.contains("fn describe(&self) -> &'static str"),
      "{file}: and take its published signature:\n{text}"
    );
  }
}

/// A top-level class block for a type the file does not declare is `instance`
/// with the word deleted: `Shape u32` (a foreign type, two files) and
/// `Label Square` (a type of another crate).
#[test]
fn a_top_level_class_block_is_an_instance_for_a_type_declared_elsewhere() {
  let root = generated("top-level");
  let uses = rust(&root, "crates/up/src/uses.rs");
  let main = rust(&root, "crates/down/src/main.rs");
  let _ = std::fs::remove_dir_all(&root);
  assert!(uses.contains("impl Shape for u32"), "{uses}");
  assert!(main.contains("impl Label for Square"), "{main}");
}

/// A constructor-class instance written away from its class is published in
/// its own file's sidecar, and an import of the class's name from that file
/// reaches it: the template is copied at `Result` in both crates, and no
/// class, instance or template reaches the Rust.
#[test]
fn a_constructor_class_instance_travels_from_the_file_that_holds_it() {
  let root = generated("constructor");
  let sidecar = rust(&root, "crates/up/vlt/result_monad.vlt.md.sig");
  let up = rust(&root, "crates/up/src/result_monad.rs");
  let main = rust(&root, "crates/down/src/main.rs");
  let _ = std::fs::remove_dir_all(&root);
  assert!(sidecar.contains("| Monad (Result e)"), "{sidecar}");
  for (file, text) in [("result_monad", &up), ("main", &main)] {
    assert!(
      text.contains("fn __vlt_both_result"),
      "{file}: the template should be copied at `Result`:\n{text}"
    );
    assert!(!text.contains("trait Monad"), "{file}: {text}");
  }
}

/// A state-indexed type publishes its marker fields, and a literal in another
/// file or crate is filled in from them.
#[test]
fn a_state_indexed_literal_in_another_file_fills_its_marker() {
  let root = generated("typestate");
  let sidecar = rust(&root, "crates/up/vlt/door.vlt.md.sig");
  let door = rust(&root, "crates/up/src/door.rs");
  let uses = rust(&root, "crates/up/src/uses.rs");
  let main = rust(&root, "crates/down/src/main.rs");
  let _ = std::fs::remove_dir_all(&root);
  assert!(sidecar.contains("|: markers Door __vlt_s\n"), "{sidecar}");
  assert!(
    door.contains("pub __vlt_s: std::marker::PhantomData<S>"),
    "{door}"
  );
  for (file, text) in [("uses", &uses), ("main", &main)] {
    assert!(
      text.contains("__vlt_s: std::marker::PhantomData"),
      "{file}: the literal should carry the marker:\n{text}"
    );
    assert!(!text.contains("#[voltaic::markers"), "{file}: {text}");
  }
}

/// A unit's file publishes its units and the dimensions it declares types for,
/// and a file importing them writes none of those types or operators: it imports
/// the types it names, from another file and from another crate.
#[test]
fn units_are_declared_once_in_their_file_and_imported_elsewhere() {
  let root = generated("units");
  let sidecar = rust(&root, "crates/up/vlt/measure.vlt.md.sig");
  let uses = rust(&root, "crates/up/src/uses.rs");
  let main = rust(&root, "crates/down/src/main.rs");
  let _ = std::fs::remove_dir_all(&root);
  assert!(sidecar.contains("|: unit m 0:m:1\n"), "{sidecar}");
  assert!(sidecar.contains("|: dimension 0:m:1 1:s:-1\n"), "{sidecar}");
  assert!(
    uses.contains("use crate::measure::{M, S, MPerS};"),
    "{uses}"
  );
  assert!(main.contains("use up::measure::{M, S};"), "{main}");
  for (file, text) in [("uses", &uses), ("main", &main)] {
    assert!(!text.contains("pub struct M<T>"), "{file}: {text}");
    assert!(!text.contains("for M<T>"), "{file}: {text}");
  }
}

/// A public function over an open record publishes its opening, and a file
/// that calls it with a record it declares implements the published trait for
/// that record, in that file, through the import's module.
#[test]
fn an_open_record_function_of_another_file_takes_this_files_records() {
  let root = generated("records");
  let sidecar = rust(&root, "crates/up/vlt/named.vlt.md.sig");
  let uses = rust(&root, "crates/up/src/uses.rs");
  let main = rust(&root, "crates/down/src/main.rs");
  let _ = std::fs::remove_dir_all(&root);
  assert!(
    sidecar.contains("|: opens greet 0 __vlt_record_name name: String\n"),
    "{sidecar}"
  );
  assert!(
    uses.contains("impl crate::named::__vlt_record_name for Pet"),
    "{uses}"
  );
  assert!(
    main.contains("impl up::named::__vlt_record_name for City"),
    "{main}"
  );
}

/// A dimension the units' own file never declares has no type anywhere, so a
/// file that measures one is refused rather than declaring it a second time.
#[test]
fn a_dimension_its_units_file_does_not_declare_is_refused() {
  let root = repo_root()
    .join("target/cross-file-features")
    .join(format!("refused-{}", std::process::id()));
  let _ = std::fs::remove_dir_all(&root);
  copy_tree(&fixture(), &root);
  std::fs::copy(
    fixture().join("refused/accel.vlt.md"),
    root.join("crates/up/vlt/accel.vlt.md"),
  )
  .expect("should copy the refused file");
  let mut last = None;
  for _ in 0..2 {
    let mut command = Command::new(env!("CARGO_BIN_EXE_voltaic"));
    command.args(["gen", "--workspace"]);
    last = Some(clean(command, &root));
  }
  let _ = std::fs::remove_dir_all(&root);
  let out = last.expect("gen ran");
  let shown = stderr(&out);
  assert!(!out.status.success(), "gen should refuse accel.vlt.md");
  assert!(shown.contains("VLT0141"), "{shown}");
  assert!(shown.contains("`MPerS2` is measured here"), "{shown}");
}
