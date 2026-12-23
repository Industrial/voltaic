//! Industrial/voltaic#53, doc 126: type-directed hole filling.
//!
//! Each `tests/holes/<name>.vlt.md` holds one `?name` hole, and `<name>.expected`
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
    .filter(|path| voltaic_lexer::is_voltaic(path))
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
    let source = voltaic_lexer::voltaic_text(
      &path,
      std::fs::read_to_string(&path).expect("the case should read"),
    );
    let expected = std::fs::read_to_string(voltaic_lexer::replace_suffix(&path, "expected"))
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
    let source = voltaic_lexer::voltaic_text(
      &path,
      std::fs::read_to_string(&path).expect("the case should read"),
    );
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
  let largest = root.join("voltaic-driver/vlt/specialise.vlt.md");
  let mut source = voltaic_lexer::voltaic_text(
    &largest,
    std::fs::read_to_string(&largest).expect("the largest file should read"),
  );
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

/// A scratch project that depends on `probe`, as `voltaic-cli`'s `sig_import`
/// builds one: a lock file naming the crate, and its imported signatures in
/// the cache under `target/`, which git ignores.
fn dependency_project() -> PathBuf {
  let rustdoc = Path::new(env!("CARGO_MANIFEST_DIR")).join("../voltaic-cli/tests/rustdoc");
  let root = std::env::temp_dir().join(format!("voltaic-holes-{}", std::process::id()));
  std::fs::remove_dir_all(&root).ok();
  let sigs = root.join("target/voltaic/sigs");
  std::fs::create_dir_all(&sigs).expect("should make the cache");
  std::fs::copy(rustdoc.join("app.lock"), root.join("Cargo.lock")).expect("should copy the lock");
  std::fs::copy(
    rustdoc.join("probe.imported"),
    sigs.join("probe-0.1.0-61.vlt.sig"),
  )
  .expect("should copy the signatures");
  root
}

/// Tier 3, doc 126 §3: a dependency's item is a candidate once its imported
/// signature gives it a type, and it is inserted under the path that reaches
/// it. Each candidate is inserted and analysed in the project, as the in-crate
/// ones are.
#[test]
fn a_dependency_item_is_offered_and_analyses_when_inserted() {
  let root = dependency_project();
  let corpus = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/holes_dependency");
  let read = corpus.join("read.vlt.md");
  let page = std::fs::read_to_string(&read).expect("the case should read");
  let source = voltaic_lexer::voltaic_text(&read, page.clone());
  let expected = std::fs::read_to_string(corpus.join("read.expected"))
    .expect("the case has its expectation")
    .trim()
    .to_string();
  let path = root.join("read.vlt.md");
  std::fs::write(&path, &page).expect("should place the case in the project");

  let mut holes = voltaic_lsp::holes_in_at(&source, &path);
  assert_eq!(holes.len(), 1, "the case holds exactly one hole");
  let hole = holes.remove(0);
  let offered = voltaic_lsp::candidates_at(&source, hole.span.0, &path);
  let first: Vec<String> = offered
    .iter()
    .take(voltaic_lsp::OFFERED)
    .map(|c| c.text.clone())
    .collect();
  assert!(
    first.contains(&expected),
    "`{expected}` is not among {first:?}"
  );
  assert!(
    voltaic_lsp::candidates(&source, hole.span.0)
      .iter()
      .all(|c| !c.text.contains("probe::")),
    "without the project's imported signatures nothing from `probe` has a type to offer"
  );

  for candidate in offered {
    let filled = format!(
      "{}{}{}",
      &source[..hole.span.0],
      candidate.text,
      &source[hole.span.1..]
    );
    let mut program = voltaic_parser::parse_source(&filled).expect("a filled case should parse");
    let analysis = voltaic_driver::analyse_at(&mut program, &path);
    let refused: Vec<String> = analysis
      .open
      .iter()
      .filter(|open| open.code != Code::HoleUnfilled)
      .map(|open| format!("{:?}: {}", open.code, open.shown))
      .collect();
    assert!(
      refused.is_empty(),
      "inserting `{}` is refused: {refused:?}",
      candidate.text
    );
  }
  std::fs::remove_dir_all(&root).ok();
}
