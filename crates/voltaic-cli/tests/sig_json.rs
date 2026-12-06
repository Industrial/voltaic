//! `voltaic sig --json` — plan 100 leaf 3 (Industrial/voltaic#173).
//!
//! Leaf 3 asks for `voltaic sig <file>` to print judgements and for `--json`
//! "for the LSP". The JSON is the plain listing's content as data: per file,
//! per definition, its `name`, `type`, `row` (the effects, one string each) and
//! `modes` (one `{parameter, mode}` per parameter). The document carries
//! `"format": "voltaic-sig/1"` so a consumer — the language server, or #38's
//! JSON-on-every-command — can tell this shape from a later one.
//!
//! Two things are asserted, and they are different claims:
//!
//! 1. **The shape**, as a blessable file. Each `.vlt` under `tests/sig_json/`
//!    has its expected `.json` beside it; `VOLTAIC_UPDATE=1` rewrites them and
//!    then fails the run, so a changed shape is reviewed rather than absorbed.
//! 2. **The content agrees with the plain listing.** The JSON is rebuilt into
//!    `name : type ! row @ parameter mode, …` and compared with what
//!    `voltaic sig` prints for the same file, so the two outputs cannot drift
//!    apart — a definition the JSON dropped or a mode it misreported fails here
//!    even after an update run blessed the `.json`.

use std::path::{Path, PathBuf};
use std::process::Command;

/// Every `.vlt` under `tests/sig_json/`, sorted.
fn cases() -> Vec<PathBuf> {
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/sig_json");
  let mut found: Vec<PathBuf> = std::fs::read_dir(&dir)
    .unwrap_or_else(|e| panic!("should read {}: {e}", dir.display()))
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| p.extension().is_some_and(|x| x == "vlt"))
    .collect();
  found.sort();
  found
}

/// Run `voltaic sig` with `extra` before the file, returning stdout; a failing
/// run is a test failure, with stderr shown.
fn sig(extra: &[&str], source: &Path) -> String {
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("sig")
    .args(extra)
    .arg(source)
    .output()
    .expect("should run the voltaic binary");
  assert!(
    out.status.success(),
    "voltaic sig {extra:?} {} failed:\n{}",
    source.display(),
    String::from_utf8_lossy(&out.stderr)
  );
  String::from_utf8_lossy(&out.stdout).to_string()
}

/// The JSON with the absolute path replaced by the file name, so the
/// expectation does not depend on where the repository is checked out.
fn listing_of(source: &Path) -> String {
  let name = source.file_name().expect("a name").to_string_lossy();
  sig(&["--json"], source).replace(&source.display().to_string(), &name)
}

#[test]
fn every_case_matches_its_expected_json() {
  let updating = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let cases = cases();
  assert!(!cases.is_empty(), "the sig_json corpus should not be empty");

  for source in &cases {
    let actual = listing_of(source);
    let expected_path = source.with_extension("json");
    if updating {
      std::fs::write(&expected_path, &actual).expect("should write the expectation");
      continue;
    }
    let expected = std::fs::read_to_string(&expected_path).unwrap_or_else(|e| {
      panic!(
        "{} has no expectation ({e}); run with VOLTAIC_UPDATE=1 to record one",
        source.display()
      )
    });
    assert_eq!(
      actual,
      expected,
      "{} lists differently; re-run with VOLTAIC_UPDATE=1 if the change was deliberate \
       and read the diff — a changed key is a change to a published format",
      source.display()
    );
  }

  assert!(
    !updating,
    "the expectations were rewritten; re-run without VOLTAIC_UPDATE to check them"
  );
}

/// One definition from the JSON, written back as the plain listing's line.
fn plain_line(definition: &serde_json::Value) -> String {
  let text = |v: &serde_json::Value| v.as_str().expect("a string").to_string();
  let mut line = format!(
    "{} : {}",
    text(&definition["name"]),
    text(&definition["type"])
  );
  let row: Vec<String> = definition["row"]
    .as_array()
    .expect("row is a list")
    .iter()
    .map(text)
    .collect();
  if !row.is_empty() {
    line.push_str(&format!(" ! {}", row.join(" + ")));
  }
  let modes: Vec<String> = definition["modes"]
    .as_array()
    .expect("modes is a list")
    .iter()
    .map(|m| format!("{} {}", text(&m["parameter"]), text(&m["mode"])))
    .collect();
  if !modes.is_empty() {
    line.push_str(&format!(" @ {}", modes.join(", ")));
  }
  line
}

#[test]
fn the_json_says_what_the_plain_listing_says() {
  for source in cases() {
    let document: serde_json::Value =
      serde_json::from_str(&sig(&["--json"], &source)).expect("stdout is one JSON document");
    assert_eq!(document["format"], "voltaic-sig/1");
    let files = document["files"].as_array().expect("files is a list");
    assert_eq!(files.len(), 1, "one input, one file entry");
    assert_eq!(files[0]["file"], source.display().to_string());

    let rebuilt: Vec<String> = files[0]["definitions"]
      .as_array()
      .expect("definitions is a list")
      .iter()
      .map(plain_line)
      .collect();
    let plain: Vec<String> = sig(&[], &source).lines().map(str::to_string).collect();
    assert!(
      !plain.is_empty(),
      "{} lists no definitions, so it asserts nothing",
      source.display()
    );
    assert_eq!(
      rebuilt,
      plain,
      "{}: the JSON and the plain listing disagree",
      source.display()
    );
  }
}

/// A `.json` with no `.vlt` beside it is a stale expectation nothing reads.
#[test]
fn every_expectation_has_a_program() {
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/sig_json");
  for entry in std::fs::read_dir(&dir).expect("should read the corpus") {
    let path = entry.expect("should read an entry").path();
    if path.extension().is_some_and(|x| x == "json") {
      assert!(
        path.with_extension("vlt").exists(),
        "{} has no program beside it",
        path.display()
      );
    }
  }
}
