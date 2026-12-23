//! Industrial/voltaic#38: every command that answers once has `--json`, and
//! each answer is one document with the schema `docs/JSON_OUTPUT.md` states.
//!
//! One case per command, each a file under `tests/json/`:
//!
//! ```text
//! tests/json/lift.json      what `voltaic lift --json tests/lift/kept.rs` prints
//! ```
//!
//! `build`, `check`, `fmt`, `gen` and the Rust-check command are in
//! `diagnostics_json.rs` (#50); `sig`, `explain` and `hash` keep their own
//! shapes and their own tests. `VOLTAIC_UPDATE=1` re-records the documents.

mod support;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn expectation(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/json")
    .join(format!("{name}.json"))
}

fn voltaic_in(cwd: &Path, args: &[&str]) -> Output {
  let mut command = Command::new(env!("CARGO_BIN_EXE_voltaic"));
  for (key, _) in std::env::vars_os() {
    let name = key.to_string_lossy();
    if name.starts_with("CARGO") || name.starts_with("RUST") {
      command.env_remove(&key);
    }
  }
  command.env("RUSTC", support::rustc());
  command
    .args(args)
    .current_dir(cwd)
    .output()
    .expect("should run the voltaic binary")
}

fn voltaic(args: &[&str]) -> Output {
  voltaic_in(&root(), args)
}

fn scratch(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-json-out-{}-{tag}", std::process::id()));
  std::fs::remove_dir_all(&dir).ok();
  std::fs::create_dir_all(&dir).expect("should make a scratch directory");
  dir
}

/// Stdout is exactly one document of the shared schema, stderr is empty, and
/// the document is the recorded one.
fn recorded(name: &str, out: &Output) -> serde_json::Value {
  assert!(
    out.stderr.is_empty(),
    "{name}: stderr should be empty: {}",
    String::from_utf8_lossy(&out.stderr)
  );
  let value: serde_json::Value = serde_json::from_slice(&out.stdout)
    .unwrap_or_else(|e| panic!("{name}: stdout should be one JSON document: {e}"));
  assert_eq!(value["schema"], 1, "{name}");
  assert!(value["diagnostics"].is_array(), "{name}");
  for found in value["diagnostics"].as_array().into_iter().flatten() {
    let entry = found.as_object().expect("a diagnostic is an object");
    for key in entry.keys() {
      assert!(
        voltaic_diag::WIRE_FIELDS.contains(&key.as_str()),
        "{name}: `{key}` is not a field of the schema"
      );
    }
    for key in voltaic_diag::WIRE_FIELDS {
      assert!(
        *key == "help" || entry.contains_key(*key),
        "{name}: a diagnostic lacks `{key}`"
      );
    }
  }

  let path = expectation(name);
  let actual = String::from_utf8_lossy(&out.stdout).to_string();
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&path, &actual).expect("should write the expectation");
    return value;
  }
  let expected = std::fs::read_to_string(&path).unwrap_or_else(|e| {
    panic!(
      "{} is missing ({e}); run with VOLTAIC_UPDATE=1 to record it",
      path.display()
    )
  });
  assert_eq!(
    actual,
    expected,
    "{} differs; re-run with VOLTAIC_UPDATE=1 if the change was deliberate",
    path.display()
  );
  value
}

#[test]
fn eval_answers_with_the_type_and_the_value() {
  if support::skip_without_rustc("eval_answers_with_the_type_and_the_value") {
    return;
  }
  let out = voltaic(&["eval", "--no-project", "--json", "1 + 2"]);
  assert!(out.status.success());
  let found = recorded("eval", &out);
  assert_eq!(found["value"], "3");
}

#[test]
fn eval_reports_a_compile_error_as_diagnostics() {
  if support::skip_without_rustc("eval_reports_a_compile_error_as_diagnostics") {
    return;
  }
  let out = voltaic(&["eval", "--no-project", "--json", "missing + 1"]);
  assert!(!out.status.success());
  let found = recorded("eval_error", &out);
  assert_eq!(found["diagnostics"][0]["severity"], "error");
}

#[test]
fn ts_prints_the_text_when_no_file_is_named() {
  let out = voltaic(&[
    "ts",
    "--json",
    "crates/voltaic-ts/tests/golden/contract.vlt.md",
  ]);
  assert!(out.status.success());
  let found = recorded("ts", &out);
  let golden = std::fs::read_to_string(root().join("crates/voltaic-ts/tests/golden/contract.ts"))
    .expect("should read the golden");
  assert_eq!(found["text"], golden.as_str());
}

#[test]
fn lift_reports_what_it_kept_as_warnings() {
  let out = voltaic(&["lift", "--json", "crates/voltaic-cli/tests/lift/kept.rs"]);
  assert!(out.status.success());
  let found = recorded("lift", &out);
  assert_eq!(found["diagnostics"][0]["severity"], "warning");
}

#[test]
fn lift_refuses_what_is_not_rust_as_a_diagnostic() {
  let out = voltaic(&[
    "lift",
    "--json",
    "crates/voltaic-cli/tests/lift/not_rust.rs",
  ]);
  assert!(!out.status.success());
  let found = recorded("lift_error", &out);
  assert_eq!(found["diagnostics"][0]["severity"], "error");
}

#[test]
fn migrate_lists_every_file_with_its_class() {
  let out = voltaic(&[
    "migrate",
    "--dry-run",
    "--json",
    "crates/voltaic-cli/tests/migrate/compound.vlt",
  ]);
  assert!(out.status.success());
  let found = recorded("migrate", &out);
  assert_eq!(found["dry_run"], true);
  assert_eq!(found["files"].as_array().map(Vec::len), Some(1));
}

#[test]
fn migrate_refuses_json_beside_a_rewrite_flag() {
  let out = voltaic(&[
    "migrate",
    "--json",
    "--imports",
    "crates/voltaic-cli/tests/migrate/compound.vlt",
  ]);
  assert!(!out.status.success());
  assert!(out.stdout.is_empty());
}

#[test]
fn new_lists_the_files_it_wrote() {
  let dir = scratch("new");
  let out = voltaic_in(&dir, &["new", "demo", "--json"]);
  assert!(out.status.success());
  let found = recorded("new", &out);
  for file in found["files"].as_array().expect("a list of files") {
    let relative = file.as_str().expect("a path");
    assert!(dir.join("demo").join(relative).is_file(), "{relative}");
  }
  std::fs::remove_dir_all(&dir).ok();
}

/// The gate the ticket asks for: the schema is documented, and the document
/// names every key a command adds.
#[test]
fn the_schema_document_names_every_key() {
  let text = std::fs::read_to_string(root().join("docs/JSON_OUTPUT.md"))
    .expect("should read docs/JSON_OUTPUT.md");
  for field in voltaic_diag::WIRE_FIELDS {
    assert!(
      text.contains(&format!("`{field}`")),
      "docs/JSON_OUTPUT.md does not describe `{field}`"
    );
  }
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/json");
  for entry in std::fs::read_dir(&dir).expect("should read tests/json") {
    let path = entry.expect("an entry").path();
    let raw = std::fs::read_to_string(&path).expect("should read the expectation");
    let value: serde_json::Value = serde_json::from_str(&raw).expect("a JSON document");
    for key in value.as_object().expect("an object").keys() {
      assert!(
        text.contains(&format!("`{key}`")),
        "docs/JSON_OUTPUT.md does not describe `{key}`, which {} carries",
        path.display()
      );
    }
  }
}
