//! `voltaic new` creates a project that builds, tests and runs under plain Cargo.
//!
//! Industrial/voltaic#37, doc 86 §8.9. The template is the tree under
//! `crates/voltaic-cli/template/`, embedded in the binary file by file. These
//! tests create it from the built binary and then hand it to real Cargo, so the
//! template cannot rot: a surface change that breaks `src/app.vlt`, or a driver
//! change that breaks `build.rs`, fails here.
//!
//! The project pins `voltaic-driver` and `voltaic-diag` to this compiler's
//! version on crates.io. The build here patches both to this tree's crates,
//! which is what a release will publish, so the check runs before the release
//! rather than after it.

mod support;

use std::path::{Path, PathBuf};
use std::process::Command;

fn workspace() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn template() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("template")
}

/// A fresh, empty scratch directory for one test.
fn scratch(test: &str) -> PathBuf {
  let dir = Path::new(env!("CARGO_TARGET_TMPDIR"))
    .join("new_project")
    .join(test);
  if dir.exists() {
    std::fs::remove_dir_all(&dir).expect("should clear the scratch directory");
  }
  std::fs::create_dir_all(&dir).expect("should create the scratch directory");
  dir
}

fn voltaic_new(target: &Path) -> std::process::Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("new")
    .arg(target)
    .output()
    .expect("should run the voltaic binary")
}

/// Every file of the template, relative to the template's root.
fn template_files(dir: &Path, root: &Path, out: &mut Vec<PathBuf>) {
  for entry in std::fs::read_dir(dir).expect("should read the template") {
    let path = entry.expect("should read a template entry").path();
    if path.is_dir() {
      template_files(&path, root, out);
    } else {
      out.push(
        path
          .strip_prefix(root)
          .expect("under the root")
          .to_path_buf(),
      );
    }
  }
}

/// `cargo` in the created project, with the outer build's environment removed
/// (see `cargo_project.rs` for why) and the two Voltaic crates patched to this
/// tree.
fn cargo(project: &Path, args: &[&str]) -> std::process::Output {
  let cargo = support::cargo_path().expect("caller should check skip_without_cargo");
  let mut command = Command::new(cargo);
  command.current_dir(project);
  for name in ["voltaic-driver", "voltaic-diag"] {
    let path = workspace().join("crates").join(name);
    command.arg("--config").arg(format!(
      "patch.crates-io.{name}.path = {:?}",
      path.display().to_string()
    ));
  }
  command.args(args);

  for (key, _) in std::env::vars_os() {
    let name = key.to_string_lossy();
    if name.starts_with("CARGO") || name.starts_with("RUST") {
      command.env_remove(&key);
    }
  }
  command.env("RUSTC", support::rustc());

  command
    .output()
    .expect("should run cargo in the created project")
}

#[test]
fn it_writes_every_template_file_with_the_placeholders_filled() {
  let target = scratch("writes").join("demo");
  let out = voltaic_new(&target);
  assert!(
    out.status.success(),
    "voltaic new should succeed:\n{}",
    String::from_utf8_lossy(&out.stderr)
  );

  let mut files = Vec::new();
  template_files(&template(), &template(), &mut files);
  assert!(!files.is_empty(), "the template should have files");
  for relative in files {
    let source =
      std::fs::read_to_string(template().join(&relative)).expect("should read the template file");
    let written_as = match relative.to_str() {
      Some("Cargo.toml.in") => PathBuf::from("Cargo.toml"),
      _ => relative.clone(),
    };
    let written = std::fs::read_to_string(target.join(&written_as))
      .unwrap_or_else(|e| panic!("{} was not written: {e}", written_as.display()));
    let expected = source
      .replace("{{name}}", "demo")
      .replace("{{voltaic_version}}", env!("CARGO_PKG_VERSION"));
    assert_eq!(written, expected, "{}", written_as.display());
    assert!(
      !written.contains("{{"),
      "{} still holds a placeholder",
      written_as.display()
    );
  }
}

#[test]
fn it_refuses_a_directory_that_is_not_empty() {
  let target = scratch("refuses");
  let marker = target.join("keep.txt");
  std::fs::write(&marker, "mine").expect("should write the marker");

  let out = voltaic_new(&target);
  let stderr = String::from_utf8_lossy(&out.stderr);
  assert!(
    !out.status.success(),
    "a non-empty directory should be refused"
  );
  assert!(stderr.contains("not empty"), "{stderr}");
  let left: Vec<_> = std::fs::read_dir(&target)
    .expect("should read the directory")
    .collect();
  assert_eq!(
    left.len(),
    1,
    "nothing should have been written beside the marker"
  );
}

#[test]
fn it_refuses_a_name_cargo_would_refuse() {
  let target = scratch("name").join("1st");
  let out = voltaic_new(&target);
  assert!(!out.status.success(), "a leading digit should be refused");
  assert!(!target.exists(), "nothing should have been created");
}

/// The ticket's acceptance criterion: `voltaic new demo && cd demo && cargo
/// test && cargo run` succeeds.
#[test]
fn the_created_project_tests_and_runs_under_cargo() {
  if support::skip_without_rustc("the_created_project_tests_and_runs_under_cargo")
    || support::skip_without_cargo("the_created_project_tests_and_runs_under_cargo")
  {
    return;
  }
  let target = scratch("runs").join("demo");
  let created = voltaic_new(&target);
  assert!(
    created.status.success(),
    "voltaic new should succeed:\n{}",
    String::from_utf8_lossy(&created.stderr)
  );

  let tested = cargo(&target, &["test", "--quiet"]);
  assert!(
    tested.status.success(),
    "`cargo test` should pass in the created project:\n{}\n{}",
    String::from_utf8_lossy(&tested.stdout),
    String::from_utf8_lossy(&tested.stderr)
  );

  let ran = cargo(&target, &["run", "--quiet"]);
  assert!(
    ran.status.success(),
    "`cargo run` should succeed in the created project:\n{}",
    String::from_utf8_lossy(&ran.stderr)
  );
  let expected = std::fs::read_to_string(
    Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/new_project/run.stdout"),
  )
  .expect("should read the expected output");
  assert_eq!(String::from_utf8_lossy(&ran.stdout), expected);
}
