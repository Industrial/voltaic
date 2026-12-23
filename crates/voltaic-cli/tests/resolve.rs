//! A name that is not bound in its file resolves against the crate, the
//! `Cargo.toml` dependencies, then `std` (Industrial/voltaic#350, doc 97
//! §10.56), and `VLT0501` reports two candidates at one level.
//!
//! The fixtures are `tests/resolve/`, copied into a scratch workspace: the
//! resolver climbs to the workspace root and reads each crate's manifest.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/resolve")
    .join(name)
}

fn workspace(label: &str, crates: &[(&str, &[&str])]) -> PathBuf {
  let root = std::env::temp_dir().join(format!("voltaic-resolve-{}-{label}", std::process::id()));
  std::fs::remove_dir_all(&root).ok();
  write_new(&root.join("Cargo.toml"), "[workspace]\n");
  for (name, deps) in crates {
    let dir = root.join("crates").join(name);
    std::fs::create_dir_all(dir.join("vlt")).expect("should create a crate");
    let mut manifest = format!("[package]\nname = \"{name}\"\n\n[dependencies]\n");
    for dep in *deps {
      manifest.push_str(&format!("{dep} = {{ path = \"../{dep}\" }}\n"));
    }
    std::fs::write(dir.join("Cargo.toml"), manifest).expect("should write a manifest");
  }
  root
}

fn write_new(path: &Path, text: &str) {
  std::fs::create_dir_all(path.parent().expect("a parent")).expect("should create the root");
  std::fs::write(path, text).expect("should write a file");
}

fn place(root: &Path, fixture_name: &str, to: &str) -> PathBuf {
  let target = root.join(to);
  std::fs::copy(fixture(fixture_name), &target).expect("should copy a fixture");
  target
}

fn build(source: &Path) -> Output {
  let out = source.with_extension("vrs");
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg("--plain")
    .arg(source)
    .arg("-o")
    .arg(&out)
    .output()
    .expect("should run voltaic")
}

fn built(source: &Path) -> String {
  let output = build(source);
  assert!(
    output.status.success(),
    "{} should build:\n{}",
    source.display(),
    String::from_utf8_lossy(&output.stderr)
  );
  std::fs::read_to_string(source.with_extension("vrs")).expect("should read the generated Rust")
}

#[test]
fn a_std_name_with_its_import_deleted_builds_the_same() {
  let root = workspace("std", &[("app", &[])]);
  let written = place(&root, "std_with_import.vlt", "crates/app/vlt/written.vlt");
  let bare = place(&root, "std_bare.vlt", "crates/app/vlt/bare.vlt");
  let with = built(&written);
  let without = built(&bare);
  std::fs::remove_dir_all(&root).ok();
  assert_eq!(with, without);
}

#[test]
fn a_dependency_name_resolves_without_an_import() {
  let root = workspace("dependency", &[("app", &["geo"]), ("geo", &[])]);
  place(&root, "shape.vlt", "crates/geo/vlt/lib.vlt");
  let user = place(&root, "use_shape.vlt.md", "crates/app/vlt/user.vlt.md");
  let rust = built(&user);
  std::fs::remove_dir_all(&root).ok();
  assert!(
    rust.contains("use geo::Shape;"),
    "the dependency's name should be imported:\n{rust}"
  );
}

#[test]
fn a_name_two_dependencies_export_is_ambiguous() {
  let root = workspace(
    "ambiguous",
    &[("app", &["geo", "geo-two"]), ("geo", &[]), ("geo-two", &[])],
  );
  place(&root, "shape.vlt", "crates/geo/vlt/lib.vlt");
  place(&root, "shape.vlt", "crates/geo-two/vlt/lib.vlt");
  let user = place(&root, "use_shape.vlt.md", "crates/app/vlt/user.vlt.md");
  let output = build(&user);
  std::fs::remove_dir_all(&root).ok();
  let stderr = String::from_utf8_lossy(&output.stderr);
  assert!(!output.status.success(), "an ambiguous name must not build");
  assert!(stderr.contains("VLT0501"), "{stderr}");
  assert!(
    stderr.contains("geo::Shape") && stderr.contains("geo_two::Shape"),
    "both candidates should be named:\n{stderr}"
  );
}
