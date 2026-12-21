//! Industrial/voltaic#53, doc 126: type-directed hole filling.
//!
//! Each `tests/holes/<name>.vlt` holds one `?name` hole, and `<name>.expected`
//! the expression that must be among the first five candidates. Every
//! candidate offered is inserted in place of the hole, and the program must
//! then analyse with nothing refused but the holes a function candidate leaves.

use std::path::{Path, PathBuf};
use std::time::Instant;

use voltaic_diag::Code;

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/holes")
}

fn cases() -> Vec<PathBuf> {
  let mut found: Vec<PathBuf> = std::fs::read_dir(corpus())
    .expect("the hole corpus should exist")
    .map(|entry| entry.expect("a directory entry").path())
    .filter(|path| path.extension().is_some_and(|e| e == "vlt"))
    .collect();
  found.sort();
  found
}

fn hole_of(source: &str) -> voltaic_lsp::Hole {
  let mut holes = voltaic_lsp::holes_in(source);
  assert_eq!(holes.len(), 1, "a case holds exactly one hole");
  holes.remove(0)
}

#[test]
fn the_expected_expression_is_among_the_first_five_candidates() {
  for path in cases() {
    let source = std::fs::read_to_string(&path).expect("the case should read");
    let expected = std::fs::read_to_string(path.with_extension("expected"))
      .expect("every case has its expectation")
      .trim()
      .to_string();
    let hole = hole_of(&source);
    let offered: Vec<String> = voltaic_lsp::candidates(&source, hole.span.0)
      .into_iter()
      .take(voltaic_lsp::OFFERED)
      .map(|c| c.text)
      .collect();
    assert!(
      offered.contains(&expected),
      "{}: `{expected}` is not among {offered:?}",
      path.display()
    );
  }
}

#[test]
fn every_candidate_analyses_when_inserted() {
  for path in cases() {
    let source = std::fs::read_to_string(&path).expect("the case should read");
    let hole = hole_of(&source);
    for candidate in voltaic_lsp::candidates(&source, hole.span.0) {
      let filled = format!(
        "{}{}{}",
        &source[..hole.span.0],
        candidate.text,
        &source[hole.span.1..]
      );
      let mut program = voltaic_parser::parse_source(&filled).expect("a filled case should parse");
      let analysis = voltaic_driver::analyse(&mut program);
      let refused: Vec<String> = analysis
        .open
        .iter()
        .filter(|open| open.code != Code::HoleUnfilled)
        .map(|open| format!("{:?}: {}", open.code, open.shown))
        .collect();
      assert!(
        refused.is_empty(),
        "{}: inserting `{}` is refused: {refused:?}",
        path.display(),
        candidate.text
      );
    }
  }
}

/// Doc 126 §3 records this measurement: the largest `.vlt` in the workspace with
/// one hole appended, parsed, solved and searched.
#[test]
fn the_search_on_the_largest_file_is_measured() {
  let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("..");
  let largest = root.join("voltaic-driver/vlt/specialise.vlt");
  let mut source = std::fs::read_to_string(&largest).expect("the largest file should read");
  source.push_str("\nzz_probe : usize -> usize\nzz_probe n = n + ?fill\n");
  let hole = hole_of(&source);
  let started = Instant::now();
  let offered = voltaic_lsp::candidates(&source, hole.span.0);
  let elapsed = started.elapsed();
  eprintln!(
    "{} bytes: {} candidates in {} ms (search budget {} ms)",
    source.len(),
    offered.len(),
    elapsed.as_millis(),
    voltaic_lsp::BUDGET_MS
  );
  assert!(
    offered.iter().any(|c| c.text == "n"),
    "the parameter fits: {offered:?}"
  );
}
