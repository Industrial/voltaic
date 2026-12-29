//! The content-hash corpus — Industrial/voltaic#55, `docs/112 - 114 - Content Hashes.md`.
//!
//! `voltaic hash` gives every top-level definition a hash of its normalised
//! syntax tree combined, Merkle-style, with the hashes of the same-crate
//! definitions it names. The corpus under `tests/hash/` is the rules written as
//! fixture pairs, which is what the ticket's fourth acceptance criterion asks
//! for:
//!
//! - `same/<case>/a.vlt` and every other `.vlt` or `.vlt.md` beside it are spellings of one
//!   program that must hash alike: a renamed local, a reformat, a comment, `$`
//!   against parentheses, an import against a name `names.vlt` resolves, a
//!   receiver's binder, definition order, and a literate `.vlt.md`.
//! - `differ/<case>/a.vlt` and `differ/<case>/b.vlt` are two programs, and
//!   `changes.txt` names **exactly** the definitions whose hash must move: the
//!   edited one and every definition that reaches it, and nothing else.
//! - `unit/vlt/` is a crate's `vlt/` directory, where a definition reaches a
//!   sibling file's definitions through `crate::` paths, and `unit/changed/`
//!   holds the edited sibling.
//!
//! Every fixture also carries its `<file>.hash.expect`, the exact output of
//! `voltaic hash <file>`, which pins the hashes themselves: the third criterion,
//! *the same on two machines and across two clean builds*, is CI checking these
//! files on a machine that did not write them. They were `<file>.vlt.hash`
//! sidecars until voltaic 4 moved a source's hashes into its interface file's
//! hash section (doc 143 §1.7), and were renamed so that nothing mistakes them
//! for a format that no longer exists. `VOLTAIC_UPDATE=1` rewrites them and then
//! fails, so a changed hash is reviewed rather than absorbed.

use std::path::{Path, PathBuf};
use std::process::Command;

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/hash")
}

fn cases(kind: &str) -> Vec<PathBuf> {
  let mut found: Vec<PathBuf> = std::fs::read_dir(corpus().join(kind))
    .expect("should read the corpus")
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| p.is_dir())
    .collect();
  found.sort();
  assert!(!found.is_empty(), "tests/hash/{kind}/ has no cases");
  found
}

/// The other spellings of a case: every `.vlt` or `.vlt.md` in it but `a.vlt`.
fn others(case: &Path) -> Vec<PathBuf> {
  let mut found: Vec<PathBuf> = std::fs::read_dir(case)
    .expect("should read a case")
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| {
      let name = p
        .file_name()
        .unwrap_or_default()
        .to_string_lossy()
        .to_string();
      name != "a.vlt" && (name.ends_with(".vlt") || name.ends_with(".vlt.md"))
    })
    .collect();
  found.sort();
  assert!(
    !found.is_empty(),
    "{} has no second spelling",
    case.display()
  );
  found
}

fn voltaic(args: &[&str]) -> std::process::Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .output()
    .expect("should run the voltaic binary")
}

/// `name -> hash`, from `voltaic hash <file>`, sorted by name.
fn hashes(file: &Path) -> Vec<(String, String)> {
  let shown = file.display().to_string();
  let out = voltaic(&["hash", &shown]);
  assert!(
    out.status.success(),
    "voltaic hash {shown} failed:\n{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let mut rows: Vec<(String, String)> = String::from_utf8_lossy(&out.stdout)
    .lines()
    .map(|line| {
      let (name, hash) = line.split_once('\t').expect("a line is `name<TAB>hash`");
      (name.to_string(), hash.to_string())
    })
    .collect();
  rows.sort();
  rows
}

#[test]
fn every_same_pair_hashes_alike() {
  for case in cases("same") {
    let left = hashes(&case.join("a.vlt"));
    assert!(!left.is_empty(), "{} defines nothing", case.display());
    for other in others(&case) {
      assert_eq!(
        left,
        hashes(&other),
        "{} must hash like a.vlt",
        other.display()
      );
    }
  }
}

#[test]
fn every_differ_pair_moves_exactly_the_named_hashes() {
  for case in cases("differ") {
    let left = hashes(&case.join("a.vlt"));
    let right = hashes(&case.join("b.vlt"));
    let mut moved: Vec<String> = left
      .iter()
      .filter(|row| !right.contains(row))
      .map(|row| row.0.clone())
      .collect();
    moved.sort();
    let listed =
      std::fs::read_to_string(case.join("changes.txt")).expect("should read changes.txt");
    let mut wanted: Vec<String> = listed
      .lines()
      .map(str::to_string)
      .filter(|l| !l.is_empty())
      .collect();
    wanted.sort();
    assert_eq!(
      moved,
      wanted,
      "{}: the definitions whose hash moved are not the ones changes.txt names",
      case.display()
    );
  }
}

#[test]
fn an_edit_in_a_sibling_file_reaches_its_dependents_across_the_crate() {
  let unit = corpus().join("unit");
  let scratch = std::env::temp_dir().join(format!("voltaic-hash-unit-{}", std::process::id()));
  let vlt = scratch.join("vlt");
  std::fs::create_dir_all(&vlt).expect("should create the scratch crate");
  for name in ["lib.vlt", "numbers.vlt"] {
    std::fs::copy(unit.join("vlt").join(name), vlt.join(name)).expect("should copy the crate");
  }
  let before = hashes(&vlt.join("lib.vlt"));
  std::fs::copy(unit.join("changed/numbers.vlt"), vlt.join("numbers.vlt"))
    .expect("should copy the edited sibling");
  let after = hashes(&vlt.join("lib.vlt"));
  std::fs::remove_dir_all(&scratch).ok();

  let moved: Vec<&str> = before
    .iter()
    .filter(|row| !after.contains(row))
    .map(|row| row.0.as_str())
    .collect();
  assert_eq!(
    moved,
    ["scaled"],
    "`scaled` names `base` through an import and must move with it; `qualified` names \
     `spare`, which did not change, and `untouched` names neither"
  );
}

/// Every `.vlt` and `.vlt.md` of the corpus, sorted.
fn sources(dir: &Path) -> Vec<PathBuf> {
  let mut found = Vec::new();
  let mut pending = vec![dir.to_path_buf()];
  while let Some(at) = pending.pop() {
    for entry in std::fs::read_dir(&at)
      .expect("should read the corpus")
      .flatten()
    {
      let path = entry.path();
      let name = path.to_string_lossy().to_string();
      if path.is_dir() {
        pending.push(path);
      } else if name.ends_with(".vlt") || name.ends_with(".vlt.md") {
        found.push(path);
      }
    }
  }
  found.sort();
  found
}

fn expectation(source: &Path) -> PathBuf {
  PathBuf::from(format!("{}.hash.expect", source.display()))
}

fn printed(source: &Path) -> String {
  let shown = source.display().to_string();
  let out = voltaic(&["hash", &shown]);
  assert!(
    out.status.success(),
    "voltaic hash {shown} failed:\n{}",
    String::from_utf8_lossy(&out.stderr)
  );
  String::from_utf8_lossy(&out.stdout).to_string()
}

#[test]
fn every_fixture_expectation_is_current() {
  let updating = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let mut moved = Vec::new();
  for source in sources(&corpus()) {
    let target = expectation(&source);
    let now = printed(&source);
    let recorded = std::fs::read_to_string(&target).unwrap_or_default();
    if now == recorded {
      continue;
    }
    if updating {
      std::fs::write(&target, &now).expect("should write an expectation");
    }
    moved.push(target.display().to_string());
  }
  assert!(
    moved.is_empty(),
    "{}:\n  {}\n{}",
    if updating {
      "rewrote these expectations; review the diff and re-run without VOLTAIC_UPDATE"
    } else {
      "a fixture's hash moved"
    },
    moved.join("\n  "),
    "under the same `vh1` tag a moved hash is a broken promise (doc 114 §5): either the \
     normalisation changed, and the tag must be bumped, or the change is a bug. Regenerate \
     with `VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test hash` only after deciding which."
  );
}

/// `--emit` writes the hashes into the interface file's hash section, and
/// `--check` reads that section (doc 143 §1.7): no `.hash` file is written.
#[test]
fn emit_and_check_act_on_the_interface_files_hash_section() {
  let scratch = std::env::temp_dir().join(format!("voltaic-hash-check-{}", std::process::id()));
  let _ = std::fs::remove_dir_all(&scratch);
  std::fs::create_dir_all(&scratch).expect("should create a scratch directory");
  let copy = scratch.join("numbers.vlt");
  std::fs::copy(corpus().join("unit/vlt/numbers.vlt"), &copy).expect("should copy a fixture");
  let shown = copy.display().to_string();
  let missing = voltaic(&["hash", "--check", &shown]);
  let emitted = voltaic(&["hash", "--emit", &shown]);
  let current = voltaic(&["hash", "--check", &shown]);
  let interface = std::fs::read_to_string(scratch.join("numbers.vlt.sig")).unwrap_or_default();
  let legacy = scratch.join("numbers.vlt.hash").exists();
  std::fs::remove_dir_all(&scratch).ok();
  assert!(
    !missing.status.success(),
    "a missing interface file must fail the check"
  );
  assert!(String::from_utf8_lossy(&missing.stderr).contains("is missing"));
  assert!(
    emitted.status.success(),
    "{}",
    String::from_utf8_lossy(&emitted.stderr)
  );
  assert!(
    current.status.success(),
    "{}",
    String::from_utf8_lossy(&current.stderr)
  );
  assert!(
    interface.starts_with("# voltaic interface ") && interface.contains("\nhash vh1:"),
    "--emit writes the interface file with its hash section:\n{interface}"
  );
  assert!(!legacy, "--emit no longer writes a `.hash` sidecar");
}
#[test]
fn json_lists_file_name_and_hash() {
  let file = corpus().join("same/order/a.vlt");
  let shown = file.display().to_string();
  let out = voltaic(&["hash", "--json", &shown]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let parsed: serde_json::Value =
    serde_json::from_slice(&out.stdout).expect("--json should print JSON");
  let rows = parsed
    .as_array()
    .expect("an array, one entry per definition");
  assert_eq!(rows.len(), hashes(&file).len());
  for row in rows {
    for key in ["file", "name", "hash"] {
      assert!(
        row.get(key).is_some_and(|v| v.is_string()),
        "{row} has no {key}"
      );
    }
    let hash = row["hash"].as_str().expect("a string");
    let hex = hash
      .strip_prefix("vh1:")
      .expect("every hash carries its tag");
    assert_eq!(hex.len(), 64, "BLAKE3, as 64 hex characters");
    assert!(hex.chars().all(|c| c.is_ascii_hexdigit()));
  }
}
