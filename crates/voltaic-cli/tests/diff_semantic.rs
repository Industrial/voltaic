//! `voltaic diff --semantic` — Industrial/voltaic#534, doc 143 §4.3.
//!
//! A two-commit scratch repository: `tests/diff_semantic/base.vlt.md` is
//! committed, `work.vlt.md` is the work tree, and each definition must land in
//! its row. The ticket's criterion, *"the semantic diff lists definitions whose
//! text changed and whose hash did not"*, is the `unchanged` row: `total` is
//! relaid and its local renamed, and its hash holds.

use std::path::Path;
use std::process::Command;

/// A git hook exports `GIT_DIR`, `GIT_WORK_TREE` and `GIT_INDEX_FILE` for the
/// repository being committed to, and a test run from one inherits them: every
/// git call below, and the `voltaic` that calls git, would then act on that
/// repository instead of the scratch one. Each command drops them.
const GIT_ENVIRONMENT: &[&str] = &[
  "GIT_DIR",
  "GIT_WORK_TREE",
  "GIT_INDEX_FILE",
  "GIT_OBJECT_DIRECTORY",
  "GIT_ALTERNATE_OBJECT_DIRECTORIES",
  "GIT_COMMON_DIR",
  "GIT_PREFIX",
];

fn isolated(program: &str) -> Command {
  let mut command = Command::new(program);
  for name in GIT_ENVIRONMENT {
    command.env_remove(name);
  }
  command
}

fn git(dir: &Path, args: &[&str]) {
  let out = isolated("git")
    .args([
      "-c",
      "user.name=voltaic",
      "-c",
      "user.email=voltaic@example.invalid",
      "-c",
      "commit.gpgsign=false",
    ])
    .args(args)
    .current_dir(dir)
    .output()
    .expect("should run git");
  assert!(
    out.status.success(),
    "git {args:?}: {}",
    String::from_utf8_lossy(&out.stderr)
  );
}

#[test]
fn each_definition_lands_in_its_row() {
  let fixtures = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/diff_semantic");
  let repo = std::env::temp_dir().join(format!("voltaic-diff-semantic-{}", std::process::id()));
  let _ = std::fs::remove_dir_all(&repo);
  let src = repo.join("src");
  std::fs::create_dir_all(&src).expect("should create the scratch repository");
  git(&repo, &["init", "-q"]);
  std::fs::copy(fixtures.join("base.vlt.md"), src.join("app.vlt.md")).expect("should copy");
  git(&repo, &["add", "."]);
  git(&repo, &["commit", "-q", "-m", "base"]);
  std::fs::copy(fixtures.join("work.vlt.md"), src.join("app.vlt.md")).expect("should copy");
  let out = isolated(env!("CARGO_BIN_EXE_voltaic"))
    .args(["diff", "--semantic", "HEAD", "--json"])
    .current_dir(&repo)
    .output()
    .expect("should run voltaic");
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let value: serde_json::Value = serde_json::from_slice(&out.stdout).expect("JSON");
  assert_eq!(value["schema"], 1);
  let rows: Vec<(String, String)> = value["definitions"]
    .as_array()
    .expect("definitions")
    .iter()
    .map(|r| {
      (
        r["name"].as_str().unwrap_or("").to_string(),
        r["row"].as_str().unwrap_or("").to_string(),
      )
    })
    .collect();
  let row_of = |name: &str| {
    rows
      .iter()
      .find(|r| r.0 == name)
      .map(|r| r.1.clone())
      .unwrap_or_else(|| panic!("{name} is not listed: {value}"))
  };
  assert_eq!(row_of("total"), "unchanged", "{value}");
  assert_eq!(row_of("step"), "changed", "{value}");
  assert_eq!(row_of("scale"), "api", "{value}");
  assert_eq!(row_of("new_name"), "renamed", "{value}");
  assert_eq!(row_of("dropped"), "api", "{value}");
  assert_eq!(row_of("fresh"), "api", "{value}");
  let plain = isolated(env!("CARGO_BIN_EXE_voltaic"))
    .args(["diff", "--semantic", "HEAD"])
    .current_dir(&repo)
    .output()
    .expect("should run voltaic");
  let text = String::from_utf8_lossy(&plain.stdout);
  assert!(text.contains("unchanged  src/app.vlt.md: total"), "{text}");
  assert!(
    text.contains("do not mean rustc gives the same verdict"),
    "{text}"
  );
  let _ = std::fs::remove_dir_all(&repo);
}
