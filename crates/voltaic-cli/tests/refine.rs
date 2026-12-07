//! `tests/refine/`: programs whose refinements the solver discharges, and the
//! erasure every one of them must show.
//!
//! Plan 97 (`docs/95 - 97 - Refinements.md`) leaves 5 and 6. A refinement is
//! checked at every call site at compile time and **erased**: the `.vrs` holds
//! no assertion, no `debug_assert`, no `Option`, nothing derived from the
//! predicate. The strongest form of that is not a text search but an identity:
//! each program is built twice, once as written and once with every
//! `(name where predicate)` cut back to `name`, and the two `.vrs` files must be
//! byte-identical. A refinement that emitted anything would fail it.
//!
//! Each program also runs, and prints what its `.stdout` says, so an accepted
//! program is known to be a working one. The rejected programs are UI cases
//! (`tests/ui/refinement_*.vlt`), one per `VLT08xx` code.
//!
//! The stage needs Z3 (`VOLTAIC_SOLVER`, or `z3` on `PATH`); without it every
//! program here is `VLT0802` and the suite fails, which is the point.

mod support;

use std::path::{Path, PathBuf};

fn corpus() -> Vec<PathBuf> {
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../tests/refine");
  let mut found: Vec<PathBuf> = std::fs::read_dir(&dir)
    .unwrap_or_else(|e| panic!("should read {}: {e}", dir.display()))
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| p.extension().is_some_and(|x| x == "vlt"))
    .collect();
  found.sort();
  found
}

/// The source with every refinement cut back to its parameter's name, from the
/// spans the parser recorded.
fn unrefined(source: &str) -> String {
  let program = voltaic_parser::parse_source(source).expect("a corpus program should parse");
  let mut cuts: Vec<(usize, usize, String)> = Vec::new();
  for item in &program.items {
    if let voltaic_ast::Item::Fn(f) = item {
      for clause in &f.clauses {
        for refinement in &clause.refinements {
          cuts.push((
            refinement.span.0,
            refinement.span.1,
            refinement.name.text.clone(),
          ));
        }
      }
    }
  }
  assert!(!cuts.is_empty(), "a corpus program should refine something");
  cuts.sort_by_key(|cut| std::cmp::Reverse(cut.0));
  let mut text = source.to_string();
  for (start, end, name) in cuts {
    text.replace_range(start..end, &name);
  }
  text
}

#[test]
fn the_corpus_is_not_empty() {
  assert!(
    corpus().len() >= 5,
    "tests/refine/ should hold §3's accepted programs"
  );
}

#[test]
fn every_refined_program_is_accepted_and_prints_its_expectation() {
  for source in corpus() {
    let case = support::transpile_path(&source);
    let printed = case.run();
    let expected_path = source.with_extension("stdout");
    if std::env::var_os("VOLTAIC_UPDATE").is_some() {
      std::fs::write(&expected_path, &printed).expect("should write the expectation");
      continue;
    }
    let expected = std::fs::read_to_string(&expected_path)
      .unwrap_or_else(|e| panic!("{} needs a .stdout beside it: {e}", source.display()));
    assert_eq!(
      printed,
      expected,
      "{} printed something else",
      source.display()
    );
  }
  assert!(
    std::env::var_os("VOLTAIC_UPDATE").is_none(),
    "expectations rewritten; review the diff and re-run without VOLTAIC_UPDATE"
  );
}

/// Doc 95 §5 criterion 2, as an identity rather than a search.
#[test]
fn a_refinement_is_erased_from_the_generated_rust() {
  for source in corpus() {
    let text = std::fs::read_to_string(&source).expect("should read the program");
    let stem = source.file_stem().expect("a stem").to_str().expect("UTF-8");
    let plain_dir = std::env::temp_dir().join(format!("voltaic-unrefined-{}", std::process::id()));
    std::fs::create_dir_all(&plain_dir).expect("should create a scratch directory");
    let plain = plain_dir.join(format!("{stem}.vlt"));
    std::fs::write(&plain, unrefined(&text)).expect("should write the unrefined twin");
    let refined = support::transpile_path(&source);
    let bare = support::transpile_path(&plain);
    std::fs::remove_dir_all(&plain_dir).ok();
    assert_eq!(
      refined.rust,
      bare.rust,
      "{}: the refinement changed the generated Rust",
      source.display()
    );
    for trace in ["assert", "panic!", "unreachable!", "Option<"] {
      assert!(
        !refined.rust.contains(trace),
        "{}: the generated Rust contains `{trace}`",
        source.display()
      );
    }
  }
}
