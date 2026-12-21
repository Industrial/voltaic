//! `tests/refine/`: programs whose refinements the solver discharges, and the
//! erasure every one of them must show.
//!
//! Plan 97 (`docs/95 - 97 - Refinements.md`) leaves 5 and 6. A refinement is
//! checked at every call site at compile time and **erased**: the `.vrs` holds
//! no assertion, no `debug_assert`, no `Option`, nothing derived from the
//! predicate. The strongest form of that is not a text search but an identity:
//! each program is built twice, once as written and once with every
//! `(name where predicate)` cut back to `name`, and the two `.vrs` files must be
//! byte-identical, ignoring only the `let _ = &name;` lines that keep a refinement-only parameter from warning (#605). A refinement that emitted anything else would fail it.
//!
//! Each program also runs, and prints what its `.stdout` says, so an accepted
//! program is known to be a working one. The rejected programs are UI cases
//! (`tests/ui/refinement_*.vlt`), one per `VLT08xx` code.
//!
//! # The one exception: a checking constructor (#52)
//!
//! A refined `data` names the function that checks it at run time
//! (`@voltaic::refine check = Port::parse`). That check is the author's own
//! code, returning the author's own `Option Port`, so the identity still holds
//! with the type's `where` and its attribute cut away as well: the compiler
//! inserts nothing for them either. Only the text search for `Option<` is
//! skipped for such a program, and for any program whose own source names `Option` (#607),
//! because the `Option` is the author's. Doc 95
//! §10.13 records the exception; every program without such a declaration is
//! held to the full search.
//!
//! # Postconditions, and `@checked` (#155)
//!
//! A postcondition is a refinement on the result type, `: u64 where result <=
//! balance`, and is erased like a refined parameter when it is proved: the
//! twin cuts its `where` away too, and the identity must still hold.
//!
//! `@checked` is the ruled exception (doc 95 §10.14): a clause the solver
//! cannot prove becomes an `assert!` at entry or exit. A program that uses it
//! is held to the opposite of the search, its Rust must contain `assert!`,
//! and the identity is not asked of it.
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

/// Whether the program declares a refined type with a checking constructor,
/// or a ranged integer, whose generated `new` is its checking constructor
/// (#156).
fn checks_at_the_boundary(source: &str) -> bool {
  let program = voltaic_parser::parse_source(source).expect("a corpus program should parse");
  program.items.iter().any(
    |item| matches!(item, voltaic_ast::Item::Data(d) if d.refinement.is_some() || d.range.is_some()),
  )
}

/// Whether a function in the program is `@checked`, so that what the solver
/// cannot prove is asserted at run time (#155).
fn checks_at_run_time(source: &str) -> bool {
  let program = voltaic_parser::parse_source(source).expect("a corpus program should parse");
  program.items.iter().any(|item| {
    matches!(item, voltaic_ast::Item::Fn(f) if f.leading.iter().any(|t| t.is_checked_contract()))
  })
}

/// The source with every refinement cut back to its parameter's name, from the
/// spans the parser recorded, and every refined type's `where` and
/// `@voltaic::refine` line cut away.
fn unrefined(source: &str) -> String {
  let program = voltaic_parser::parse_source(source).expect("a corpus program should parse");
  let mut cuts: Vec<(usize, usize, String)> = Vec::new();
  for item in &program.items {
    match item {
      voltaic_ast::Item::Fn(f) => {
        if let Some(ensures) = &f.sig.ensures {
          cuts.push((ensures.span.0, ensures.span.1, String::new()));
        }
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
      voltaic_ast::Item::Data(d) => {
        let Some(refinement) = &d.refinement else {
          continue;
        };
        cuts.push((refinement.span.0, refinement.span.1, String::new()));
        for hook in d.leading.iter().filter(|t| t.is_refine_hook()) {
          let end = source[hook.span.1..]
            .find('\n')
            .map_or(source.len(), |n| hook.span.1 + n + 1);
          cuts.push((hook.span.0, end, String::new()));
        }
      }
      _ => {}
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

/// The generated Rust without the `let _ = &name;` lines the emitter writes for
/// a parameter that only a refinement mentions (#605), so rustc does not warn
/// of an unused variable. They are the one thing a refinement is allowed to
/// leave behind, and the identity ignores exactly them.
fn without_borrow_lines(rust: &str) -> String {
  rust
    .lines()
    .filter(|line| {
      let trimmed = line.trim();
      let Some(name) = trimmed
        .strip_prefix("let _ = &")
        .and_then(|rest| rest.strip_suffix(';'))
      else {
        return true;
      };
      name.is_empty() || !name.chars().all(|c| c.is_alphanumeric() || c == '_')
    })
    .collect::<Vec<_>>()
    .join("\n")
}

/// #605: a parameter that only a refinement mentions is bound with
/// `let _ = &name;`, so a build of the fixture reports no warning.
#[test]
fn a_parameter_used_only_in_a_refinement_does_not_warn() {
  if support::skip_without_rustc("a_parameter_used_only_in_a_refinement_does_not_warn") {
    return;
  }
  let source =
    Path::new(env!("CARGO_MANIFEST_DIR")).join("../../tests/refine/refinement_only_param.vlt");
  let dir = std::env::temp_dir().join(format!("voltaic-refine-unused-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  let vlt = dir.join("refinement_only_param.vlt");
  std::fs::copy(&source, &vlt).expect("should copy the fixture");
  let out = std::process::Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("check")
    .arg(&vlt)
    .arg("--plain")
    .output()
    .expect("should run the voltaic binary");
  std::fs::remove_dir_all(&dir).ok();
  let stderr = String::from_utf8_lossy(&out.stderr);
  assert!(out.status.success(), "the fixture should build:\n{stderr}");
  assert_eq!(stderr, "", "and say nothing");
}

/// Doc 95 §5 criterion 2, as an identity rather than a search.
#[test]
fn a_refinement_is_erased_from_the_generated_rust() {
  for source in corpus() {
    let text = std::fs::read_to_string(&source).expect("should read the program");
    if checks_at_run_time(&text) {
      let refined = support::transpile_path(&source);
      assert!(
        refined.rust.contains("assert!("),
        "{}: a `@checked` program whose clauses are all proved belongs with the others",
        source.display()
      );
      continue;
    }
    let stem = source.file_stem().expect("a stem").to_str().expect("UTF-8");
    let plain_dir = std::env::temp_dir().join(format!("voltaic-unrefined-{}", std::process::id()));
    std::fs::create_dir_all(&plain_dir).expect("should create a scratch directory");
    let plain = plain_dir.join(format!("{stem}.vlt"));
    std::fs::write(&plain, unrefined(&text)).expect("should write the unrefined twin");
    let refined = support::transpile_path(&source);
    let bare = support::transpile_path(&plain);
    std::fs::remove_dir_all(&plain_dir).ok();
    assert_eq!(
      without_borrow_lines(&refined.rust),
      without_borrow_lines(&bare.rust),
      "{}: the refinement changed the generated Rust",
      source.display()
    );
    let checking = checks_at_the_boundary(&text);
    for trace in ["assert", "panic!", "unreachable!", "Option<"] {
      if (checking || text.contains("Option")) && trace == "Option<" {
        continue;
      }
      assert!(
        !refined.rust.contains(trace),
        "{}: the generated Rust contains `{trace}`",
        source.display()
      );
    }
  }
}
