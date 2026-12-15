//! Industrial/voltaic#45: `voltaic sig --import` reads a dependency's rustdoc
//! JSON into a signature file, and Lattice reads that file at a call into the
//! dependency (`docs/112 - 114 - Dependency Signatures.md`).
//!
//! # The corpus, `tests/rustdoc/`
//!
//! - `probe/` is the dependency, one item per row of doc 112 §3's mapping.
//! - `probe.json` is its rustdoc JSON, made by `regenerate.sh` with the nightly
//!   `devenv.nix` pins. CI has no nightly, so the JSON is committed and every test
//!   here reads it rather than running rustdoc.
//! - `probe.imported` is what the import writes from it, as `probe-0.1.0-61.vlt.sig`
//!   (not committed under that name: `sidecars_current.rs` reads every `.vlt.sig`).
//! - `use.vlt` calls into `probe`, `app.lock` is the lock file of a project that
//!   depends on it, and `use.stdout` / `use_without.stdout` / `use.vrs` are what
//!   `sig` prints and `build` writes with and without the imported signatures.
//! - `old_format.json` and `.stderr`: a format this voltaic does not read.
//!
//! The project cases run in a scratch directory, because the cache lives under
//! `target/`, which git ignores.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/rustdoc")
}

fn scratch(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-sig-import-{}-{tag}", std::process::id()));
  std::fs::remove_dir_all(&dir).ok();
  std::fs::create_dir_all(&dir).expect("should make a scratch directory");
  dir
}

fn voltaic(dir: &Path, args: &[&str]) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .current_dir(dir)
    .env_remove("VOLTAIC_RUSTDOC_TOOLCHAIN")
    .output()
    .expect("should run the voltaic binary")
}

fn expect(name: &str, actual: &str) {
  let path = corpus().join(name);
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

/// A project that depends on `probe`: its lock file and `use.vlt`, and the
/// imported signatures in the cache when `cached` says so.
fn project(tag: &str, cached: bool) -> PathBuf {
  let root = scratch(tag);
  std::fs::copy(corpus().join("app.lock"), root.join("Cargo.lock")).expect("should copy the lock");
  std::fs::copy(corpus().join("use.vlt"), root.join("use.vlt")).expect("should copy the source");
  if cached {
    let sigs = root.join("target/voltaic/sigs");
    std::fs::create_dir_all(&sigs).expect("should make the cache");
    let name = "probe-0.1.0-61.vlt.sig";
    std::fs::copy(corpus().join("probe.imported"), sigs.join(name))
      .expect("should copy the signatures");
  }
  root
}

#[test]
fn the_pinned_crate_reads_the_format_the_driver_names() {
  assert_eq!(
    rustdoc_types::FORMAT_VERSION,
    voltaic_driver::RUSTDOC_FORMAT,
    "rustdoc-types and RUSTDOC_FORMAT must move together, with the nightly devenv.nix pins"
  );
}

#[test]
fn rustdoc_json_imports_as_the_recorded_signature_file() {
  let out_dir = scratch("convert");
  let json = corpus().join("probe.json");
  let out = voltaic(
    &out_dir,
    &[
      "sig",
      "--import",
      "--out",
      ".",
      json.to_str().expect("a UTF-8 path"),
    ],
  );
  assert!(
    out.status.success(),
    "the import should succeed: {}",
    String::from_utf8_lossy(&out.stderr)
  );
  let written = std::fs::read_to_string(out_dir.join("probe-0.1.0-61.vlt.sig"))
    .expect("the import should name its file by crate, version and format");
  expect("probe.imported", &written);
}

#[test]
fn an_item_with_no_rank_1_image_is_left_out_rather_than_guessed() {
  let text =
    std::fs::read_to_string(corpus().join("probe.imported")).expect("should read the signatures");
  for opaque in [
    "apply",
    "shown",
    "later",
    "first",
    "exists",
    "halt",
    "Wrapper.inner",
  ] {
    assert!(
      !text
        .lines()
        .any(|line| line.starts_with(&format!("{opaque} "))),
      "`{opaque}` cannot be mapped, so it must be absent:\n{text}"
    );
  }
  assert!(
    text.contains("Point.norm method\n"),
    "a method is listed as a member:\n{text}"
  );
}

#[test]
fn another_format_is_refused_with_vlt0902() {
  let out_dir = scratch("format");
  let json = corpus().join("old_format.json");
  let out = voltaic(
    &out_dir,
    &[
      "sig",
      "--import",
      "--plain",
      "--out",
      ".",
      json.to_str().expect("a UTF-8 path"),
    ],
  );
  assert!(!out.status.success(), "another format must be refused");
  let prefix = format!("{}/", corpus().display());
  let said = String::from_utf8_lossy(&out.stderr).replace(&prefix, "");
  expect("old_format.stderr", &said);
}

#[test]
fn a_call_into_a_dependency_is_inferred_from_its_imported_signature() {
  let root = project("with", true);
  let out = voltaic(&root, &["sig", "use.vlt"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  expect("use.stdout", &String::from_utf8_lossy(&out.stdout));
}

#[test]
fn without_the_import_a_call_into_a_dependency_stays_a_hole() {
  let root = project("without", false);
  let out = voltaic(&root, &["sig", "use.vlt"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  expect("use_without.stdout", &String::from_utf8_lossy(&out.stdout));
}

#[test]
fn the_build_writes_the_types_the_imported_signatures_gave() {
  let root = project("build", true);
  let out = voltaic(&root, &["build", "use.vlt"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let written = std::fs::read_to_string(root.join("use.vrs")).expect("should write use.vrs");
  expect("use.vrs", &written);
}

#[test]
fn a_cached_dependency_is_not_imported_again() {
  let root = project("cached", true);
  let out = voltaic(&root, &["sig", "--import"]);
  assert!(
    out.status.success(),
    "with every dependency cached, the import needs no nightly: {}",
    String::from_utf8_lossy(&out.stderr)
  );
  assert_eq!(
    String::from_utf8_lossy(&out.stdout),
    "1 cached, 0 imported\n"
  );
}

#[test]
fn a_missing_dependency_without_the_nightly_names_the_requirement() {
  let root = project("missing", false);
  let out = voltaic(&root, &["sig", "--import"]);
  assert!(
    !out.status.success(),
    "nothing can be imported without the nightly"
  );
  let said = String::from_utf8_lossy(&out.stderr);
  assert!(said.contains("VOLTAIC_RUSTDOC_TOOLCHAIN"), "{said}");
  assert!(said.contains("optional"), "{said}");
}
