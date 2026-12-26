//! `voltaic fmt` on a literate `.vlt.md` formats the code in each counted block
//! and leaves every other line as it was (Industrial/voltaic#158, ruling 7).
//!
//! Each case under `tests/fmt_literate/` is a pair:
//!
//! ```text
//! tests/fmt_literate/messy.vlt.md      the page as written
//! tests/fmt_literate/messy.formatted   the page after `voltaic fmt`
//! ```
//!
//! The expectation is not named `.vlt.md`, so no walk over sources picks it up.
//! `VOLTAIC_UPDATE=1` rewrites the expectations and then fails.

use std::path::{Path, PathBuf};
use std::process::Command;

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/fmt_literate")
}

fn workspace_root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn literate_in(dir: &Path) -> Vec<PathBuf> {
  let mut found: Vec<PathBuf> = std::fs::read_dir(dir)
    .unwrap_or_else(|e| panic!("should read {}: {e}", dir.display()))
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| voltaic_driver::is_literate(p))
    .collect();
  found.sort();
  found
}

fn scratch(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-fmt-literate-{}-{tag}", std::process::id()));
  std::fs::remove_dir_all(&dir).ok();
  std::fs::create_dir_all(&dir).expect("should make a scratch directory");
  dir
}

fn fmt(args: &[&str], file: &Path) -> (bool, String) {
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("fmt")
    .args(args)
    .arg(file)
    .output()
    .expect("should run the voltaic binary");
  (
    out.status.success(),
    String::from_utf8_lossy(&out.stderr).into_owned(),
  )
}

/// Every line outside a counted block, in order.
fn prose(text: &str) -> Vec<String> {
  let blocks = voltaic_driver::code_blocks(text);
  text
    .split('\n')
    .enumerate()
    .filter(|(i, _)| !blocks.iter().any(|(start, end)| (*start..*end).contains(i)))
    .map(|(_, line)| line.to_string())
    .collect()
}

#[test]
fn every_case_formats_to_its_expectation() {
  let updating = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let cases = literate_in(&corpus());
  assert!(
    !cases.is_empty(),
    "the fmt_literate corpus should not be empty"
  );
  let mut updated = Vec::new();
  for source in &cases {
    let name = source.file_name().expect("a name");
    let dir = scratch(&name.to_string_lossy());
    let copy = dir.join(name);
    std::fs::copy(source, &copy).expect("should copy the case");
    let (ok, stderr) = fmt(&[], &copy);
    assert!(ok, "voltaic fmt failed on {}:\n{stderr}", source.display());
    let actual = std::fs::read_to_string(&copy).expect("should read the formatted page");
    std::fs::remove_dir_all(&dir).ok();

    let expected_path = voltaic_driver::replace_suffix(source, "formatted");
    if updating {
      let changed = std::fs::read_to_string(&expected_path).map_or(true, |prev| prev != actual);
      std::fs::write(&expected_path, &actual).expect("should write the expectation");
      if changed {
        updated.push(expected_path.display().to_string());
      }
      continue;
    }
    let expected = std::fs::read_to_string(&expected_path).unwrap_or_else(|e| {
      panic!(
        "{} has no expectation ({e}); run with VOLTAIC_UPDATE=1",
        source.display()
      )
    });
    assert_eq!(
      actual,
      expected,
      "{} formatted differently",
      source.display()
    );
  }
  assert!(
    updated.is_empty(),
    "updated {}; review the diff and re-run without VOLTAIC_UPDATE",
    updated.join(", ")
  );
}

/// Ruling 7: the prose and the fences are byte-identical after formatting.
#[test]
fn formatting_leaves_every_line_outside_a_block_alone() {
  for source in literate_in(&corpus()) {
    let before = std::fs::read_to_string(&source).expect("should read the case");
    let expected_path = voltaic_driver::replace_suffix(&source, "formatted");
    let Ok(after) = std::fs::read_to_string(&expected_path) else {
      continue;
    };
    assert_eq!(
      prose(&before),
      prose(&after),
      "{}: a line outside a block changed",
      source.display()
    );
  }
}

/// A formatted page is a fixed point: `fmt --check` accepts it.
#[test]
fn a_formatted_page_passes_the_check() {
  for source in literate_in(&corpus()) {
    let expected_path = voltaic_driver::replace_suffix(&source, "formatted");
    let dir = scratch("check");
    let copy = dir.join(source.file_name().expect("a name"));
    std::fs::copy(&expected_path, &copy).expect("should copy the expectation");
    let (ok, stderr) = fmt(&["--check"], &copy);
    std::fs::remove_dir_all(&dir).ok();
    assert!(
      ok,
      "{} is not a fixed point:\n{stderr}",
      expected_path.display()
    );
  }
}

/// The examples written in the 4.0 spelling, which `vlt-fmt.sh` also excludes:
/// the formatter prints an inner-scope `=` back as `:=` until batch 6 teaches it
/// the 4.0 canonical form (doc 138 §3.4).
const IN_THE_40_SPELLING: &[&str] = &["examples/scope.vlt.md"];

/// The literate examples are held to the formatter like every other example,
/// which `vlt-fmt.sh` does for `.vlt` alone.
#[test]
fn every_literate_example_is_formatted() {
  let examples = literate_in(&workspace_root().join("examples"));
  assert!(
    !examples.is_empty(),
    "examples/ should hold a literate example"
  );
  for example in examples {
    if IN_THE_40_SPELLING
      .iter()
      .any(|name| example.ends_with(name))
    {
      continue;
    }
    let (ok, stderr) = fmt(&["--check"], &example);
    assert!(ok, "{} is not formatted:\n{stderr}", example.display());
  }
}
