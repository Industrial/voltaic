//! Editions: the marker, the dispatch, and the freeze's promise (#532).
//!
//! Doc 143 §3 is the design and `docs/STABILITY.md` the policy. `4.0` is the
//! only real edition in 4.0.0, so the dispatch is exercised by a second one
//! that exists only for these tests: `test`, which reserves `probe`, and which
//! the compiler reads only when `VOLTAIC_TEST_EDITION=1` is set (§3.4).
//!
//! ```text
//! tests/edition/older.vlt.md      unmarked, so 4.0; binds `probe`; builds and runs
//! tests/edition/older.stdout      what it prints
//! tests/edition/newer.vlt.md      the same body in the test edition; refused
//! tests/edition/newer.stderr      the reserved-word diagnostics
//! tests/edition/migrated.vlt.md   `probe` renamed, in the test edition; prints older.stdout
//! tests/edition/dotted.vlt.md     the marker in the dotted path spelling
//! ```
//!
//! Every case runs with the test edition switched on, because the criterion is
//! that an older file still builds **after a newer edition exists**.
//!
//! The two gates of §3.7 are here too: every difference between editions is
//! registered on the two edition pages, and the compiler's own source is
//! written in the newest shipped edition.

mod support;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/edition")
}

fn workspace_root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn scratch(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-edition-{tag}-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  dir
}

/// `voltaic build --plain` with the test edition switched on.
fn build(case: &str, vrs: &Path) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .env(voltaic_lexer::TEST_EDITION_VARIABLE, "1")
    .arg("build")
    .arg("--plain")
    .current_dir(corpus())
    .arg(case)
    .arg("-o")
    .arg(vrs)
    .output()
    .expect("should run the voltaic binary")
}

/// Build `case`, compile it with rustc and run it, returning its stdout.
fn run(case: &str) -> String {
  let tag = case.trim_end_matches(".vlt.md");
  let dir = scratch(tag);
  let vrs = dir.join(format!("{tag}.vrs"));
  let built = build(case, &vrs);
  assert!(
    built.status.success() && built.stderr.is_empty(),
    "{case} should build with the test edition switched on:\n{}",
    String::from_utf8_lossy(&built.stderr)
  );
  let bin = dir.join("program");
  let compiled = Command::new(support::rustc())
    .args(["--edition", "2024", "-o"])
    .arg(&bin)
    .arg(&vrs)
    .output()
    .expect("should run rustc");
  assert!(
    compiled.status.success() && compiled.stderr.is_empty(),
    "rustc should compile {case}'s Rust silently:\n{}",
    String::from_utf8_lossy(&compiled.stderr)
  );
  let ran = Command::new(&bin).output().expect("should run the program");
  assert!(ran.status.success(), "{case} should exit 0");
  std::fs::remove_dir_all(&dir).ok();
  String::from_utf8_lossy(&ran.stdout).into_owned()
}

/// Compare `actual` with the expectation file, or rewrite it under
/// `VOLTAIC_UPDATE=1` and fail so the change is reviewed.
fn expect(name: &str, actual: &str) {
  let path = corpus().join(name);
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    let changed = std::fs::read_to_string(&path).map_or(true, |prev| prev != actual);
    std::fs::write(&path, actual).expect("should write the expectation");
    assert!(!changed, "rewrote {name}; review it and run again");
    return;
  }
  let expected = std::fs::read_to_string(&path)
    .unwrap_or_else(|e| panic!("{name} is missing ({e}); run with VOLTAIC_UPDATE=1"));
  assert_eq!(actual, expected, "{name} no longer matches");
}

#[test]
fn an_unmarked_file_builds_and_runs_after_a_newer_edition_exists() {
  if support::skip_without_rustc("an_unmarked_file_builds_and_runs_after_a_newer_edition_exists") {
    return;
  }
  expect("older.stdout", &run("older.vlt.md"));
}

#[test]
fn the_same_body_in_the_newer_edition_is_refused() {
  let dir = scratch("newer");
  let built = build("newer.vlt.md", &dir.join("newer.vrs"));
  std::fs::remove_dir_all(&dir).ok();
  assert!(
    !built.status.success(),
    "newer.vlt.md binds a reserved word and should be refused"
  );
  expect("newer.stderr", &String::from_utf8_lossy(&built.stderr));
}

#[test]
fn the_migrated_file_builds_in_the_newer_edition_and_prints_the_same() {
  if support::skip_without_rustc(
    "the_migrated_file_builds_in_the_newer_edition_and_prints_the_same",
  ) {
    return;
  }
  let older = std::fs::read_to_string(corpus().join("older.stdout"))
    .expect("older.stdout should exist; run with VOLTAIC_UPDATE=1");
  assert_eq!(
    run("migrated.vlt.md"),
    older,
    "the migrated program should print what the original does"
  );
}

#[test]
fn the_dotted_marker_is_the_same_marker() {
  let dir = scratch("dotted");
  let vrs = dir.join("dotted.vrs");
  let built = build("dotted.vlt.md", &vrs);
  let rust = std::fs::read_to_string(&vrs).unwrap_or_default();
  std::fs::remove_dir_all(&dir).ok();
  assert!(
    built.status.success(),
    "dotted.vlt.md should build in the test edition:\n{}",
    String::from_utf8_lossy(&built.stderr)
  );
  assert!(
    !rust.contains("#!["),
    "the edition marker is the compiler's and never reaches the Rust:\n{rust}"
  );
}

/// Every `.vlt` and `.vlt.md` under `crates/*/vlt/`.
fn compiler_sources() -> Vec<PathBuf> {
  let mut found = Vec::new();
  let crates = workspace_root().join("crates");
  for entry in std::fs::read_dir(&crates).expect("should read crates/") {
    let vlt = entry.expect("an entry").path().join("vlt");
    if vlt.is_dir() {
      found.extend(support::sources_under(&vlt));
    }
  }
  found.sort();
  found
}

/// The pages an edition difference may be written on (doc 143 §3.3): the
/// lexer's keyword table per edition, and the parser's page for branches and
/// lowerings.
const REGISTERED: &[&str] = &[
  "crates/voltaic-lexer/vlt/edition.vlt.md",
  "crates/voltaic-parser/vlt/edition.vlt.md",
];

/// A named edition, `Edition.Test` or `Edition::FourZero`, is how a branch
/// guards on one: by comparing against it or matching it. So naming a variant
/// anywhere but the registered pages is an unregistered difference. Reading
/// an edition (`Edition.from_name`) or passing one along is not.
#[test]
fn every_edition_difference_is_registered() {
  let root = workspace_root().canonicalize().expect("the workspace root");
  let mut offending = Vec::new();
  for source in compiler_sources() {
    let shown = source
      .canonicalize()
      .expect("a source")
      .strip_prefix(&root)
      .expect("under the root")
      .display()
      .to_string();
    if REGISTERED.contains(&shown.as_str()) {
      continue;
    }
    let text = std::fs::read_to_string(&source).expect("should read the source");
    for (number, line) in text.lines().enumerate() {
      for separator in ["Edition.", "Edition::"] {
        let mut rest = line;
        while let Some(at) = rest.find(separator) {
          let after = &rest[at + separator.len()..];
          let before = rest[..at].chars().next_back();
          let word_start = !before.is_some_and(|c| c.is_ascii_alphanumeric() || c == '_');
          if word_start && after.chars().next().is_some_and(|c| c.is_ascii_uppercase()) {
            offending.push(format!("{shown}:{}: {}", number + 1, line.trim()));
          }
          rest = after;
        }
      }
    }
  }
  assert!(
    offending.is_empty(),
    "an edition is named outside the registered pages ({}); register the difference there:\n{}",
    REGISTERED.join(", "),
    offending.join("\n")
  );
}

/// The edition a marker line names, for a line that is one.
fn marked_edition(line: &str) -> Option<String> {
  let trimmed = line.trim();
  let rest = trimmed
    .strip_prefix("@!voltaic::edition")
    .or_else(|| trimmed.strip_prefix("@!voltaic.edition"))?;
  Some(rest.trim().trim_matches('"').to_string())
}

/// Doc 143 §3.5 (Q24): the compiler's source is written in the newest shipped
/// edition only, read from every crate's manifest default and every file
/// marker. Absent means `4.0`.
#[test]
fn the_compiler_is_written_in_the_newest_edition() {
  let newest = voltaic_lexer::NEWEST_EDITION.name();
  let mut stale = Vec::new();
  let crates = workspace_root().join("crates");
  for entry in std::fs::read_dir(&crates).expect("should read crates/") {
    let manifest = entry.expect("an entry").path().join("Cargo.toml");
    let Ok(text) = std::fs::read_to_string(&manifest) else {
      continue;
    };
    let stated = voltaic_driver::metadata_edition(&text);
    let edition = stated
      .as_deref()
      .unwrap_or(voltaic_lexer::DEFAULT_EDITION.name());
    if edition != newest {
      stale.push(format!("{}: edition {edition}", manifest.display()));
    }
  }
  for source in compiler_sources() {
    let text = std::fs::read_to_string(&source).expect("should read the source");
    for line in text.lines() {
      if let Some(edition) = marked_edition(line)
        && edition != newest
      {
        stale.push(format!("{}: edition {edition}", source.display()));
      }
    }
  }
  assert!(
    stale.is_empty(),
    "the compiler's source should be written in edition {newest} only:\n{}",
    stale.join("\n")
  );
}
