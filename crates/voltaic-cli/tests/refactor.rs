//! `voltaic refactor` — Industrial/voltaic#534, doc 143 §4.
//!
//! Each case under `tests/refactor/<case>/` is a refactoring that is made:
//! `input/` is copied to a scratch directory, `voltaic refactor <args>` runs in
//! it, and the tree afterwards must equal `expected/` file for file, with the
//! report equal to `stdout`. `move` is a crate of three modules whose
//! `double` moves between two of them, and `rename_by_path` names its
//! definition as `crate::published::total` instead of by its place.
//! `tests/refactor/refused/<case>/` is one that is refused: the input must
//! be left untouched and the refusal must equal `refused/<case>.stderr`, which
//! `code_coverage.rs` reads as a corpus. `VOLTAIC_UPDATE=1` rewrites the
//! expectations and then fails.

use std::collections::BTreeMap;
use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/refactor")
}

fn updating() -> bool {
  std::env::var_os("VOLTAIC_UPDATE").is_some()
}

fn scratch(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-refactor-{}-{tag}", std::process::id()));
  let _ = std::fs::remove_dir_all(&dir);
  std::fs::create_dir_all(&dir).expect("should create the scratch directory");
  dir
}

/// Every file under a directory, by its path relative to it.
fn tree(root: &Path) -> BTreeMap<String, String> {
  fn walk(root: &Path, dir: &Path, found: &mut BTreeMap<String, String>) {
    for entry in std::fs::read_dir(dir).expect("should read a directory") {
      let path = entry.expect("an entry").path();
      if path.is_dir() {
        walk(root, &path, found);
      } else {
        let relative = path
          .strip_prefix(root)
          .expect("inside")
          .display()
          .to_string();
        found.insert(
          relative,
          std::fs::read_to_string(&path).expect("should read a file"),
        );
      }
    }
  }
  let mut found = BTreeMap::new();
  walk(root, root, &mut found);
  found
}

fn copy_tree(from: &Path, to: &Path) {
  for (relative, text) in tree(from) {
    let target = to.join(&relative);
    std::fs::create_dir_all(target.parent().expect("a parent")).expect("should create");
    std::fs::write(target, text).expect("should copy");
  }
}

fn refactor_in(dir: &Path, args: &str, extra: &[&str]) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("refactor")
    .args(args.split_whitespace())
    .args(extra)
    .current_dir(dir)
    .output()
    .expect("should run the voltaic binary")
}

fn args_of(case: &Path) -> String {
  std::fs::read_to_string(case.join("args")).expect("should read the case's args")
}

#[test]
fn each_refactoring_writes_its_expected_tree_and_certificate() {
  let mut rewritten = Vec::new();
  for kind in [
    "rename_local",
    "rename_private",
    "rename_published",
    "rename_by_path",
    "move",
    "move_published",
    "reorder",
  ] {
    let case = corpus().join(kind);
    let dir = scratch(kind);
    copy_tree(&case.join("input"), &dir);
    let out = refactor_in(&dir, &args_of(&case), &[]);
    let stdout = String::from_utf8_lossy(&out.stdout).to_string();
    assert!(
      out.status.success(),
      "{kind} was refused:\n{}",
      String::from_utf8_lossy(&out.stderr)
    );
    let made = tree(&dir);
    if updating() {
      let expected = case.join("expected");
      if tree_or_empty(&expected) != made
        || std::fs::read_to_string(case.join("stdout")).unwrap_or_default() != stdout
      {
        let _ = std::fs::remove_dir_all(&expected);
        copy_tree(&dir, &expected);
        std::fs::write(case.join("stdout"), &stdout).expect("should write stdout");
        rewritten.push(kind);
      }
      continue;
    }
    assert_eq!(
      made,
      tree(&case.join("expected")),
      "{kind}: the tree after the refactoring"
    );
    let recorded = std::fs::read_to_string(case.join("stdout")).expect("should read stdout");
    assert_eq!(stdout, recorded, "{kind}: the report");
  }
  assert!(
    rewritten.is_empty(),
    "rewrote {rewritten:?}; review them and run again"
  );
}

fn tree_or_empty(dir: &Path) -> BTreeMap<String, String> {
  if dir.is_dir() {
    tree(dir)
  } else {
    BTreeMap::new()
  }
}

#[test]
fn a_refused_refactoring_writes_nothing_and_names_its_code() {
  let mut rewritten = Vec::new();
  let refused = corpus().join("refused");
  for kind in ["capture", "keyword", "move_private"] {
    let case = refused.join(kind);
    let dir = scratch(&format!("refused-{kind}"));
    copy_tree(&case.join("input"), &dir);
    let out = refactor_in(&dir, &args_of(&case), &[]);
    assert!(!out.status.success(), "{kind} was not refused");
    assert_eq!(
      tree(&dir),
      tree(&case.join("input")),
      "{kind}: a refusal wrote a file"
    );
    let said = String::from_utf8_lossy(&out.stderr).to_string();
    let expected_path = refused.join(format!("{kind}.stderr"));
    if updating() {
      if std::fs::read_to_string(&expected_path).unwrap_or_default() != said {
        std::fs::write(&expected_path, &said).expect("should write the refusal");
        rewritten.push(kind);
      }
      continue;
    }
    let expected = std::fs::read_to_string(&expected_path).expect("should read the refusal");
    assert_eq!(said, expected, "{kind}: the refusal");
  }
  assert!(
    rewritten.is_empty(),
    "rewrote {rewritten:?}; review them and run again"
  );
}

/// `--dry-run` writes nothing and `--json` is the shared document with the
/// `refactor` key of doc 143 §4.2.
#[test]
fn a_dry_run_reports_the_certificate_as_json_and_writes_nothing() {
  let case = corpus().join("rename_local");
  let dir = scratch("dry");
  copy_tree(&case.join("input"), &dir);
  let out = refactor_in(&dir, &args_of(&case), &["--dry-run", "--json"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  assert_eq!(
    tree(&dir),
    tree(&case.join("input")),
    "a dry run wrote a file"
  );
  let value: serde_json::Value = serde_json::from_slice(&out.stdout).expect("JSON");
  assert_eq!(value["schema"], 1);
  let refactor = &value["refactor"];
  assert_eq!(refactor["kind"], "rename");
  assert_eq!(refactor["files"][0]["written"], false);
  assert_eq!(refactor["certificate"]["rust"], "identical-up-to");
  assert_eq!(refactor["certificate"]["substitution"], "count -> n");
  assert_eq!(
    refactor["certificate"]["hashes_moved"],
    serde_json::json!([])
  );
  assert_eq!(refactor["certificate"]["semver"], "none");
}

/// `refactor move`'s certificate in the shared document: the Rust is identical
/// up to the moved name's path, and a `pub(crate)` move changes no published
/// interface (doc 143 §4.1, §4.2).
#[test]
fn a_move_reports_its_paths_as_json() {
  let case = corpus().join("move");
  let dir = scratch("move-json");
  copy_tree(&case.join("input"), &dir);
  let out = refactor_in(&dir, &args_of(&case), &["--dry-run", "--json"]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  assert_eq!(
    tree(&dir),
    tree(&case.join("input")),
    "a dry run wrote a file"
  );
  let value: serde_json::Value = serde_json::from_slice(&out.stdout).expect("JSON");
  let refactor = &value["refactor"];
  assert_eq!(refactor["kind"], "move");
  assert_eq!(refactor["certificate"]["rust"], "identical-up-to");
  assert_eq!(
    refactor["certificate"]["substitution"],
    "crate::sizes::double -> crate::shapes::double"
  );
  assert_eq!(refactor["certificate"]["semver"], "none");
  let files: Vec<String> = refactor["files"]
    .as_array()
    .expect("files")
    .iter()
    .map(|f| f["path"].as_str().unwrap_or_default().to_string())
    .collect();
  assert_eq!(
    files,
    ["vlt/shapes.vlt.md", "vlt/sizes.vlt.md", "vlt/report.vlt.md"]
  );
}
