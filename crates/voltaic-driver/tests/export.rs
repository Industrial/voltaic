//! Python bindings from signatures: `@voltaic::export <crate>` and its refusals.
//!
//! Row 121 (`docs/119 - 121 - Python Bindings.md`, Industrial/voltaic#159). The
//! glue is checked as exact text, and no rustc runs: the binding crate is named
//! by the fixture's own source, never by the compiler, and is in no manifest here.
//!
//! The fixtures are files under `tests/export/`, with the expected `.vrs` beside
//! the one that builds. `VOLTAIC_UPDATE=1` rewrites it and then fails, so a
//! changed expectation is always reviewed.

use std::path::{Path, PathBuf};

use voltaic_driver::emit_file;

fn fixture(name: &str) -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/export")
    .join(format!("{name}.vlt.md"))
}

fn label(path: &Path) -> String {
  path
    .file_name()
    .expect("a fixture has a name")
    .to_string_lossy()
    .into_owned()
}

fn refusals(name: &str) -> Vec<(String, String)> {
  let path = fixture(name);
  match emit_file(&path, &label(&path)) {
    Ok(out) => panic!("{name} should be refused, got:\n{}", out.rust),
    Err(diagnostics) => diagnostics
      .iter()
      .map(|d| (d.code.text(), d.message.clone()))
      .collect(),
  }
}

fn refused(name: &str, code: &str, phrase: &str) {
  let found = refusals(name);
  assert!(
    found
      .iter()
      .any(|(c, message)| c == code && message.contains(phrase)),
    "{name}: expected {code} with {phrase:?}, got {found:#?}"
  );
}

#[test]
fn the_glue_matches_its_expectation() {
  let source = fixture("scorer");
  let expected_path = voltaic_lexer::replace_suffix(&source, "vrs");
  let actual = match emit_file(&source, &label(&source)) {
    Ok(out) => out.rust,
    Err(diagnostics) => panic!("scorer should build: {diagnostics:#?}"),
  };
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected_path, &actual).expect("should write the expectation");
    panic!(
      "rewrote {} — review the diff rather than absorbing it",
      expected_path.display()
    );
  }
  let expected = read_page(&expected_path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", expected_path.display()));
  assert_eq!(actual, expected, "the exported module's Rust changed");
}

#[test]
fn the_attributes_are_consumed_and_the_crate_comes_from_the_source() {
  let source = fixture("scorer");
  let out = emit_file(&source, &label(&source)).expect("scorer should build");
  assert!(!out.rust.contains("voltaic::export"), "{}", out.rust);
  assert_eq!(out.rust.matches("#[pyo3::pyfunction]").count(), 4);
  assert_eq!(out.rust.matches("#[pymodule_export]").count(), 4);
  assert!(out.rust.contains("#[pyo3(name = \"scorer\")]"));
}

#[test]
fn a_private_function_is_refused() {
  refused("private_function", "VLT0905", "must be `pub`");
}

#[test]
fn a_reference_other_than_str_is_refused_naming_the_parameter() {
  refused(
    "reference_parameter",
    "VLT0903",
    "parameter `hits` of `total`",
  );
}

#[test]
fn a_result_with_a_str_error_is_refused() {
  refused("result_return", "VLT0907", "`&str`");
}

#[test]
fn a_user_type_is_refused() {
  refused("user_data", "VLT0903", "parameter `p` of `shift`");
}

#[test]
fn a_polymorphic_generic_is_refused() {
  refused("generic", "VLT0903", "parameter `items` of `first`");
}

#[test]
fn a_function_type_is_refused() {
  refused("closure", "VLT0903", "it is a function");
}

#[test]
fn a_missing_module_name_is_refused() {
  refused(
    "no_module",
    "VLT0904",
    "never says what the module is called",
  );
}

#[test]
fn a_module_declared_outside_the_root_file_is_refused() {
  refused("crate/other", "VLT0905", "written in the crate's root file");
}

#[test]
fn a_class_and_a_result_come_out_as_exact_text() {
  let source = fixture("class");
  let expected_path = voltaic_lexer::replace_suffix(&source, "vrs");
  let actual = match emit_file(&source, &label(&source)) {
    Ok(out) => out.rust,
    Err(diagnostics) => panic!("class should build: {diagnostics:#?}"),
  };
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected_path, &actual).expect("should write the expectation");
    panic!(
      "rewrote {} - review the diff rather than absorbing it",
      expected_path.display()
    );
  }
  let expected = read_page(&expected_path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", expected_path.display()));
  assert_eq!(actual, expected, "the class module's Rust changed");
  assert!(actual.contains("#[pyo3::pyclass(get_all, set_all)]"));
  assert!(actual.contains("#[pymodule_export]\n    use super::Point;"));
}

#[test]
fn a_generic_class_is_refused() {
  refused("class_generic", "VLT0906", "no type to give a generic");
}

#[test]
fn a_class_field_python_cannot_hold_is_refused() {
  refused(
    "class_field",
    "VLT0903",
    "field `edges` of the class `Shape`",
  );
}

#[test]
fn a_result_inside_another_type_is_refused() {
  refused("result_nested", "VLT0903", "nested inside another type");
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
