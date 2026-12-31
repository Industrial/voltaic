//! The refinement cache: a verdict remembered by the query that produced it.
//!
//! Plan 97 (`docs/95 - 97 - Refinements.md`) leaf 3. The key is the BLAKE3 hash
//! of the whole SMT-LIB2 script, so it covers the predicate, the arguments it was
//! instantiated with and every hypothesis at the call site: a change to any of
//! them is a different query. A remembered `unsat` or `sat` is a fact about that
//! formula and no solver's opinion, so it survives a solver upgrade. A timeout,
//! an `unknown` or a missing solver is never remembered, because it is not an
//! answer.
//!
//! The programs are `tests/refine/`'s, the same corpus `voltaic-cli`'s
//! `refine.rs` builds and runs.

use std::path::{Path, PathBuf};

use voltaic_driver::{Queries, refine_in};
use voltaic_lattice::Solver;

fn corpus() -> Vec<PathBuf> {
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../tests/refine");
  let mut found: Vec<PathBuf> = std::fs::read_dir(&dir)
    .unwrap_or_else(|e| panic!("should read {}: {e}", dir.display()))
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| voltaic_lexer::is_voltaic(p))
    .collect();
  found.sort();
  found
}

fn program(path: &Path) -> voltaic_ast::Program {
  let source = voltaic_lexer::voltaic_text(
    path,
    std::fs::read_to_string(path).expect("should read the program"),
  );
  let mut program = voltaic_driver::parse_at(path, &source).expect("the program should parse");
  // The analysis resolves a dotted owner, `Port.parse`, to the path it names, as
  // every build does; the bare parser leaves it a field read.
  let _ = voltaic_driver::analyse_at(&mut program, path);
  program
}

fn scratch(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-refine-cache-{tag}-{}", std::process::id()));
  std::fs::remove_dir_all(&dir).ok();
  dir
}

/// The leaf's gate: a second build makes zero solver calls.
#[test]
fn a_second_run_asks_the_solver_nothing() {
  let cache = scratch("second");
  let solver = Solver::discover();
  let mut first = Queries::default();
  let mut second = Queries::default();
  for path in corpus() {
    let parsed = program(&path);
    let cold = refine_in(&parsed, &solver, Some(cache.clone()));
    assert!(cold.0.is_empty(), "{}: {:?}", path.display(), cold.0);
    let warm = refine_in(&parsed, &solver, Some(cache.clone()));
    assert!(warm.0.is_empty(), "{}: {:?}", path.display(), warm.0);
    first.asked += cold.1.asked;
    first.remembered += cold.1.remembered;
    second.asked += warm.1.asked;
    second.remembered += warm.1.remembered;
  }
  std::fs::remove_dir_all(&cache).ok();
  assert!(
    first.asked > 0,
    "the corpus should ask the solver something: {first:?}"
  );
  assert_eq!(second.asked, 0, "the warm run asked the solver: {second:?}");
  assert_eq!(second.remembered, first.asked + first.remembered);
}

/// An unanswered query is never remembered, so it is asked again, and is a
/// diagnostic again, on every run.
#[test]
fn an_unanswered_query_is_never_remembered() {
  let cache = scratch("unanswered");
  let solver = Solver {
    program: PathBuf::from("/nonexistent/voltaic-no-solver"),
    timeout_ms: 50,
  };
  let path = corpus().into_iter().next().expect("a corpus program");
  let parsed = program(&path);
  let first = refine_in(&parsed, &solver, Some(cache.clone()));
  let second = refine_in(&parsed, &solver, Some(cache.clone()));
  std::fs::remove_dir_all(&cache).ok();
  assert!(
    !first.0.is_empty() && !second.0.is_empty(),
    "a missing solver must be a diagnostic"
  );
  assert!(
    second.1.asked > 0 && second.1.remembered == 0,
    "{:?}",
    second.1
  );
}

/// Doc 95 §5 criterion 4: a program with no refinements pays nothing.
#[test]
fn a_program_with_no_refinements_asks_nothing() {
  let hello = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../examples/hello.vlt.md");
  let solver = Solver {
    program: PathBuf::from("/nonexistent/voltaic-no-solver"),
    timeout_ms: 50,
  };
  let found = refine_in(&program(&hello), &solver, None);
  assert!(found.0.is_empty());
  assert_eq!(found.1, Queries::default());
}
