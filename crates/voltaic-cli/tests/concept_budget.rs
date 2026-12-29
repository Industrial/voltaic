//! The concept budget (#536): Voltaic 4 has a fixed number of constructs, and a
//! new one needs one deleted.
//!
//! A construct is what the census counts (`docs/CONSTRUCT_CENSUS.md`, doc 144
//! §2.1): a row of `docs/GRAMMAR.md` graded `SUGARED` or `PASSTHROUGH`, one a
//! Voltaic program reaches. `HATCHED` and `UNREACHABLE` rows are not constructs
//! of the language, so a removal regrades its row `UNREACHABLE` with a failing
//! fixture, which is what #536's four removals did (`docs/DECLINED.md`).
//!
//! The count is asserted exactly, the way `keyword_usage.rs` asserts the keyword
//! list: a row added without one removed fails here, and so does a removal that
//! forgets to lower the budget, so the number in this file is always the
//! language's size. Raising it is an owner's ruling, recorded beside the row in
//! `docs/DECLINED.md` or the plan that adds it.

use std::path::PathBuf;

/// The reachable constructs after #536's census removed operator declarations,
/// pattern synonyms, `over` and broadcasting (154 before, on 2026-12-28), plus
/// the `voltaic::edition` attribute #532 added under the owner's ruling of
/// 2026-12-23 (doc 143 §3, Q22–Q24), which landed beside #536.
const BUDGET: usize = 151;

/// The rows #536 removed, which must stay unreachable: each still parses so
/// that `voltaic migrate` can read it, and is `VLT0118` everywhere else.
const REMOVED: &[&str] = &[
  "Operator declaration",
  "Pattern synonyms",
  "Functional update through a path",
  "Broadcasting `.+ .- .* ./`",
];

fn grammar() -> String {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../docs/GRAMMAR.md");
  std::fs::read_to_string(&path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

/// Each table row of `GRAMMAR.md` as its construct and its grade.
fn graded(text: &str) -> Vec<(String, String)> {
  text
    .lines()
    .filter(|line| line.starts_with("| "))
    .filter_map(|line| {
      let cells: Vec<String> = line
        .trim()
        .trim_matches('|')
        .replace("\\|", "\u{0}")
        .split('|')
        .map(|cell| cell.replace('\u{0}', "|"))
        .collect();
      let grade = cells.get(1)?.trim().trim_matches('`').to_owned();
      matches!(
        grade.as_str(),
        "SUGARED" | "PASSTHROUGH" | "HATCHED" | "UNREACHABLE"
      )
      .then(|| (cells[0].trim().to_owned(), grade))
    })
    .collect()
}

#[test]
fn the_reachable_constructs_are_the_budget() {
  let rows = graded(&grammar());
  let reachable: Vec<&String> = rows
    .iter()
    .filter(|(_, grade)| grade == "SUGARED" || grade == "PASSTHROUGH")
    .map(|(name, _)| name)
    .collect();
  assert_eq!(
    reachable.len(),
    BUDGET,
    "docs/GRAMMAR.md has {} reachable constructs and the budget is {BUDGET}. A new \
     construct needs one deleted, by an owner's ruling recorded in docs/DECLINED.md \
     (#536); a deletion lowers BUDGET in the same change",
    reachable.len()
  );
}

#[test]
fn the_constructs_the_census_removed_stay_removed() {
  let rows = graded(&grammar());
  for removed in REMOVED {
    let grade = rows
      .iter()
      .find(|(name, _)| name == removed)
      .map(|(_, grade)| grade.as_str())
      .unwrap_or_else(|| panic!("docs/GRAMMAR.md has no row `{removed}`"));
    assert_eq!(
      grade, "UNREACHABLE",
      "`{removed}` was removed by #536 (docs/DECLINED.md); bringing it back is an owner's ruling"
    );
  }
}
