//! `voltaic semver` — Industrial/voltaic#531, doc 143 §2.
//!
//! Every row of doc 143 §2.1's rule table is a fixture pair under
//! `tests/semver_rules/<row>/`: `before/` and `after/` are two versions of a
//! crate's interface files, and `verdict` is what `voltaic semver before after`
//! prints, with its exit status. `VOLTAIC_UPDATE=1` rewrites the verdicts and
//! then fails, so a changed verdict is reviewed rather than absorbed.
//!
//! The rows that need a 4.0 interface-file line (`variant`, `instance`,
//! `macro`, `hash`, `edition`, the versioned header) are written in that
//! format already: the reader takes both the 3.x sidecar and the 4.0 interface
//! file (doc 143 §1.3), so these fixtures hold whichever #529 writes.
//!
//! The rest of the file is `--check`'s exit status for a declared bump that is
//! too small, enough and too large (§2.4), and `--base` against a two-commit
//! scratch repository.

use std::path::{Path, PathBuf};
use std::process::Output;

mod isolated_git;

use isolated_git::isolated;

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/semver_rules")
}

fn voltaic_in(dir: &Path, args: &[&str]) -> Output {
  isolated(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .current_dir(dir)
    .output()
    .expect("should run the voltaic binary")
}

fn shown(out: &Output) -> String {
  let status = if out.status.success() {
    "success"
  } else {
    "failure"
  };
  format!(
    "exit: {status}\n{}{}",
    String::from_utf8_lossy(&out.stdout),
    String::from_utf8_lossy(&out.stderr)
  )
}

fn rows() -> Vec<PathBuf> {
  let mut found: Vec<PathBuf> = std::fs::read_dir(corpus())
    .expect("should read tests/semver_rules")
    .map(|e| e.expect("an entry").path())
    .filter(|p| p.is_dir())
    .collect();
  found.sort();
  found
}

#[test]
fn every_rule_has_a_fixture_and_its_verdict() {
  let updating = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let mut rewritten = Vec::new();
  let rows = rows();
  assert!(
    rows.len() >= 30,
    "the rule table has a row per fixture pair"
  );
  for row in rows {
    let name = row
      .file_name()
      .unwrap_or_default()
      .to_string_lossy()
      .to_string();
    let out = voltaic_in(&row, &["semver", "before", "after"]);
    let said = shown(&out);
    let expected_path = row.join("verdict");
    if updating {
      let old = std::fs::read_to_string(&expected_path).unwrap_or_default();
      if old != said {
        std::fs::write(&expected_path, &said).expect("should write the verdict");
        rewritten.push(name);
      }
      continue;
    }
    let expected = std::fs::read_to_string(&expected_path)
      .unwrap_or_else(|e| panic!("{name}/verdict is missing ({e}); run with VOLTAIC_UPDATE=1"));
    assert_eq!(said, expected, "{name}: the verdict changed");
  }
  assert!(
    rewritten.is_empty(),
    "rewrote the verdicts of {rewritten:?}; review them and run again"
  );
}

/// Each fixture's directory name says which bump its verdict must be, so a
/// blessed verdict cannot quietly disagree with the table.
#[test]
fn each_verdict_is_the_bump_its_row_names() {
  let majors = [
    "definition_removed",
    "type_changed",
    "effect_gained",
    "mode_asks_more",
    "parameter_added",
    "field_added",
    "field_removed",
    "method_removed",
    "variant_added",
    "variant_arity_changed",
    "variant_removed",
    "instance_removed",
    "requirement_added",
    "requirement_removed",
    "requirement_signature_changed",
    "refinement_changed",
    "contract_strengthened",
    "marker_changed",
    "macro_changed",
  ];
  let minors = [
    "definition_added",
    "effect_lost",
    "mode_asks_less",
    "method_added",
    "instance_added",
    "requires_dropped",
  ];
  let patches = ["template_changed", "hash_moved", "hash_sidecar"];
  let nones = ["parameter_renamed", "nothing_moved", "edition_changed"];
  for (names, word) in [
    (&majors[..], "major"),
    (&minors[..], "minor"),
    (&patches[..], "patch"),
    (&nones[..], "none"),
  ] {
    for name in names {
      let out = voltaic_in(
        &corpus().join(name),
        &["semver", "before", "after", "--json"],
      );
      assert!(out.status.success(), "{name}: {}", shown(&out));
      let value: serde_json::Value =
        serde_json::from_slice(&out.stdout).unwrap_or_else(|e| panic!("{name}: not JSON: {e}"));
      assert_eq!(value["bump"], word, "{name}: {value}");
      assert_eq!(value["schema"], 1, "{name}");
    }
  }
}

#[test]
fn two_majors_are_not_compared() {
  let out = voltaic_in(
    &corpus().join("majors_differ"),
    &["semver", "before", "after"],
  );
  assert!(!out.status.success());
  assert!(
    shown(&out).contains("no comparison across a migration"),
    "{}",
    shown(&out)
  );
}

#[test]
fn check_fails_only_on_a_declared_bump_that_is_too_small() {
  let dir = corpus().join("definition_added");
  for (declared, passes) in [
    ("patch", false),
    ("none", false),
    ("minor", true),
    ("major", true),
  ] {
    let out = voltaic_in(&dir, &["semver", "before", "after", "--check", declared]);
    assert_eq!(
      out.status.success(),
      passes,
      "declared {declared}: {}",
      shown(&out)
    );
  }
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

/// `--base` regenerates both sides from source with this compiler: a scratch
/// repository whose second commit adds a published definition is a minor.
#[test]
fn base_compares_a_revision_with_the_work_tree() {
  let fixtures = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/semver_base");
  let repo = std::env::temp_dir().join(format!("voltaic-semver-base-{}", std::process::id()));
  let _ = std::fs::remove_dir_all(&repo);
  let src = repo.join("src");
  std::fs::create_dir_all(&src).expect("should create the scratch repository");
  git(&repo, &["init", "-q"]);
  std::fs::copy(fixtures.join("first.vlt.md"), src.join("app.vlt.md")).expect("should copy");
  git(&repo, &["add", "."]);
  git(&repo, &["commit", "-q", "-m", "first"]);
  std::fs::copy(fixtures.join("second.vlt.md"), src.join("app.vlt.md")).expect("should copy");
  let out = voltaic_in(&repo, &["semver", "--base", "HEAD", "src", "--json"]);
  assert!(out.status.success(), "{}", shown(&out));
  let value: serde_json::Value = serde_json::from_slice(&out.stdout).expect("JSON");
  assert_eq!(value["bump"], "minor", "{value}");
  let out = voltaic_in(
    &repo,
    &["semver", "--base", "HEAD", "src", "--check", "patch"],
  );
  assert!(!out.status.success(), "{}", shown(&out));
  let _ = std::fs::remove_dir_all(&repo);
}

fn source_fixtures() -> Vec<PathBuf> {
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/semver");
  let mut found: Vec<PathBuf> = std::fs::read_dir(&dir)
    .expect("should read tests/semver")
    .map(|e| e.expect("an entry").path())
    .filter(|p| p.is_dir())
    .collect();
  found.sort();
  found
}

/// The fixtures `voltaic sig --semver` had, moved under `voltaic semver` (doc
/// 143 §2.2). Each `tests/semver/<kind>/` holds `before/`, the interface the
/// version before recorded, and `after/`, the source with the interface `voltaic
/// fmt` writes for it, which `sidecars_current.rs` holds current; `verdict` is
/// what `voltaic semver before after` prints. A kind that breaking callers
/// named in its name is a major bump, and the rest are not.
#[test]
fn every_source_fixture_has_its_verdict_and_bump() {
  let updating = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let mut rewritten = Vec::new();
  let breaking = [
    "removed",
    "narrowed",
    "union_member",
    "requires_strengthened",
    "ensures_weakened",
  ];
  let kinds = source_fixtures();
  assert_eq!(kinds.len(), 9, "the nine `sig --semver` kinds");
  for case in kinds {
    let name = case
      .file_name()
      .unwrap_or_default()
      .to_string_lossy()
      .to_string();
    let out = voltaic_in(&case, &["semver", "before", "after"]);
    let said = shown(&out);
    let expected_path = case.join("verdict");
    if updating {
      if std::fs::read_to_string(&expected_path).unwrap_or_default() != said {
        std::fs::write(&expected_path, &said).expect("should write the verdict");
        rewritten.push(name);
      }
      continue;
    }
    let expected = std::fs::read_to_string(&expected_path)
      .unwrap_or_else(|e| panic!("{name}/verdict is missing ({e}); run with VOLTAIC_UPDATE=1"));
    assert_eq!(said, expected, "{name}: the verdict changed");
    let json = voltaic_in(&case, &["semver", "before", "after", "--json"]);
    let value: serde_json::Value = serde_json::from_slice(&json.stdout).expect("JSON");
    let major = value["bump"] == "major";
    assert_eq!(
      major,
      breaking.contains(&name.as_str()),
      "{name}: bump {}",
      value["bump"]
    );
    assert_ne!(value["bump"], "none", "{name}: every kind is a change");
  }
  assert!(
    rewritten.is_empty(),
    "rewrote the verdicts of {rewritten:?}; review them and run again"
  );
}

/// `voltaic sig <source> --semver <recorded>` stays until 5.0 as the one-file
/// form (doc 143 §2.2): the same rule table and report as `voltaic semver`,
/// a note that names the new command, and a failure on a major bump.
#[test]
fn sig_semver_is_the_one_file_form_of_semver() {
  for case in source_fixtures() {
    let name = case
      .file_name()
      .unwrap_or_default()
      .to_string_lossy()
      .to_string();
    let semver = voltaic_in(&case, &["semver", "before", "after"]);
    let one = voltaic_in(
      &case,
      &["sig", "after/a.vlt.md", "--semver", "before/a.vlt.md.sig"],
    );
    assert_eq!(
      String::from_utf8_lossy(&one.stdout),
      String::from_utf8_lossy(&semver.stdout),
      "{name}: `sig --semver` reported otherwise"
    );
    let stderr = String::from_utf8_lossy(&one.stderr);
    assert!(
      stderr.contains("one-file form of `voltaic semver`"),
      "{name}: {stderr}"
    );
    let major = String::from_utf8_lossy(&semver.stdout).contains("verdict: major");
    assert_eq!(!one.status.success(), major, "{name}: {stderr}");
  }
}
