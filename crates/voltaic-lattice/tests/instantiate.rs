//! Instantiation: the table that tells the specialiser which constructor each
//! template call and each plain `do` was used at.
//!
//! Plan 105 (`docs/103 - 105 - Specialised Classes.md` §2.3, §3.1 and §5).
//! Lattice's globals stay monomorphic; only a *template* — a function whose
//! written signature bounds a higher-kinded class — and the members of such a
//! class get a `Scheme`, and only those are instantiated at a use. Each use, and
//! each `Expr::Do`, records a site; `Outcome.instantiations` keeps the sites
//! whose constructor resolved to something ground.
//!
//! The key is the span of the **name** that refers to the template (the `both`
//! in `both x y`), not the span of the whole application: that is the node the
//! specialiser renames, and it exists whether or not the name is in call
//! position. A `do` is keyed by its own span.
//!
//! Every fixture is a file under `tests/kinds/`. The last test is the invariant
//! that keeps every existing program's inference unchanged: nothing in the
//! examples or the compiler's own source produces a single entry.

use std::path::{Path, PathBuf};

use voltaic_ast::{ClauseBody, Expr, Item, Program};
use voltaic_lattice::{Effect, Instantiation, Outcome, Ty, expr_row, solve_with, walk};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> (String, Program) {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/kinds")
    .join(format!("{name}.vlt"));
  let source = std::fs::read_to_string(&path).expect("the fixture should be readable");
  let program = parse_source(&source).expect("the fixture should parse");
  (source, program)
}

fn solved(program: &Program) -> Outcome {
  let found = walk(program);
  solve_with(&found.store, &found.known)
}

fn table(name: &str) -> (String, Vec<Instantiation>) {
  let (source, program) = fixture(name);
  let outcome = solved(&program);
  (source, outcome.instantiations)
}

/// The byte offset of the `n`th occurrence of `needle` in `source`.
fn nth(source: &str, needle: &str, n: usize) -> usize {
  source
    .match_indices(needle)
    .nth(n)
    .unwrap_or_else(|| panic!("the fixture has no occurrence {n} of {needle:?}"))
    .0
}

fn text<'a>(source: &'a str, site: &Instantiation) -> &'a str {
  &source[site.span.0..site.span.1]
}

fn option() -> Ty {
  Ty::named("Option")
}

fn result_of(error: &str) -> Ty {
  Ty::applied("Result", vec![Ty::named(error)])
}

/// The acceptance criterion: a call to a template at `Option` records the
/// constructor `Option` against the call's name. The template's own `do` and
/// its own `pure` are *not* recorded — inside the template `m` is still a
/// variable, and resolving it is leaf-specialise's, per copy.
#[test]
fn a_call_to_a_template_at_option_records_option() {
  let (source, found) = table("call_site_option");
  assert_eq!(found.len(), 1, "{found:?}");
  let call = nth(&source, "both x y", 0);
  assert_eq!(found[0].span, (call, call + 4));
  assert_eq!(text(&source, &found[0]), "both");
  assert_eq!(found[0].constructor, option());
}

/// `instance Monad (Result e)`: the constructor value is `Result` with its
/// first argument removed, so the error type stays in it. Two calls at two
/// error types get two entries — which they could not if `both` were a
/// monomorphic global, because the second call would contradict the first.
#[test]
fn calls_at_two_result_types_record_each_error_type() {
  let (source, found) = table("call_site_result");
  assert_eq!(found.len(), 2, "{found:?}");
  let first = nth(&source, "both x y", 0);
  let second = nth(&source, "both x y", 1);
  assert_eq!(found[0].span, (first, first + 4));
  assert_eq!(found[0].constructor, result_of("String"));
  assert_eq!(found[1].span, (second, second + 4));
  assert_eq!(found[1].constructor, result_of("std::io::Error"));
}

/// Decision 7 (iv): with nothing written, the rows decide. Each `<-` row's
/// value unifies with `Apply { m, fresh }`, so `ma : Option<u8>` fixes `m`.
#[test]
fn a_do_with_nothing_written_is_resolved_by_its_rows() {
  let (source, found) = table("do_from_rows");
  assert_eq!(found.len(), 1, "{found:?}");
  assert_eq!(found[0].span.0, nth(&source, "do", 0));
  let block = text(&source, &found[0]);
  assert!(block.trim_end().ends_with("Some (a, b)"), "{block:?}");
  assert_eq!(found[0].constructor, option());
}

/// Decision 7 (ii): the rows here say nothing (`.first xs` is a method call
/// Lattice does not type), so `m` comes from the declared return type alone.
/// The `do`'s type is the body's, and the body already unifies with the
/// written return, so nothing `do`-specific does this.
#[test]
fn a_do_at_the_body_tail_takes_the_declared_return_head() {
  let (source, found) = table("do_declared_return");
  assert_eq!(found.len(), 1, "{found:?}");
  assert_eq!(found[0].span.0, nth(&source, "do", 0));
  assert_eq!(found[0].constructor, option());
}

/// Decision 7 (iii): the ascription on the binding the `do` is assigned to.
#[test]
fn a_do_bound_with_an_ascription_takes_the_ascribed_head() {
  let (source, found) = table("do_ascribed");
  assert_eq!(found.len(), 1, "{found:?}");
  assert_eq!(found[0].span.0, nth(&source, "do", 0));
  assert_eq!(found[0].constructor, option());
}

/// A `do` in a row of another `do` gets its own entry, and both agree because
/// the inner block's value is one of the outer block's rows.
#[test]
fn a_nested_do_gets_its_own_entry() {
  let (source, found) = table("do_nested");
  assert_eq!(found.len(), 2, "{found:?}");
  let mut starts: Vec<usize> = found.iter().map(|site| site.span.0).collect();
  starts.sort_unstable();
  assert_eq!(starts, vec![nth(&source, "do", 0), nth(&source, "do", 1)]);
  for site in &found {
    assert_eq!(site.constructor, result_of("String"));
  }
}

/// Nothing written and nothing inferable: no entry, rather than a guess. The
/// specialiser turns the absence into `VLT0130`.
#[test]
fn an_unresolvable_do_or_call_has_no_entry() {
  let (_, found) = table("do_unresolved");
  assert!(found.is_empty(), "{found:?}");
}

/// Plan 105 §13: `infer_row` used to treat a plain `do` like `do .method`,
/// whose `<-` rows read as awaits and so added `Suspends`. A `do` over
/// `Option` suspends nothing.
#[test]
fn a_plain_do_does_not_suspend() {
  let (_, program) = fixture("do_declared_return");
  let body = program
    .items
    .iter()
    .find_map(|item| match item {
      Item::Fn(f) => Some(f),
      _ => None,
    })
    .and_then(|f| match &f.clauses[0].body {
      ClauseBody::Plain(block) => block.stmts.last().map(|stmt| &stmt.expr),
      ClauseBody::Guarded(_) => None,
    })
    .expect("the fixture's body is one plain block");
  assert!(matches!(body, Expr::Do { .. }));
  assert!(!expr_row(body).holds(&Effect::Suspends));
}

fn vlt_files(dir: &Path, out: &mut Vec<PathBuf>) {
  let Ok(entries) = std::fs::read_dir(dir) else {
    return;
  };
  for entry in entries.flatten() {
    let path = entry.path();
    if path.is_dir() {
      vlt_files(&path, out);
    } else if path.extension().is_some_and(|e| e == "vlt") {
      out.push(path);
    }
  }
}

/// The hard invariant of leaf-instantiate: a program with no higher-kinded
/// class has no template and no `do`, so it records no site at all and its
/// `Outcome` is what it was before this table existed. The corpus is every
/// example with a golden — the set `voltaic-seed`'s `across_the_turn` compares
/// blob against tree — and every `.vlt` of the compiler's own source.
/// `sidecars_current` and `across_the_turn` are the byte-level witnesses for
/// the rest of the `Outcome`.
#[test]
fn no_program_in_the_existing_corpus_records_an_instantiation() {
  let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
  let mut files = Vec::new();
  for entry in std::fs::read_dir(root.join("examples"))
    .expect("examples/ exists")
    .flatten()
  {
    let path = entry.path();
    let Some(stem) = path.file_stem().map(|s| s.to_string_lossy().to_string()) else {
      continue;
    };
    if path.extension().is_some_and(|e| e == "vlt")
      && root.join(format!("tests/golden/{stem}.vrs")).exists()
    {
      files.push(path);
    }
  }
  let examples = files.len();
  assert!(
    examples > 40,
    "found only {examples} examples with a golden"
  );
  for entry in std::fs::read_dir(root.join("crates"))
    .expect("crates/ exists")
    .flatten()
  {
    vlt_files(&entry.path().join("vlt"), &mut files);
  }
  assert!(
    files.len() > examples + 100,
    "found only {} files",
    files.len()
  );
  let mut solved_count = 0;
  for path in &files {
    let source = std::fs::read_to_string(path).expect("readable");
    let Ok(program) = parse_source(&source) else {
      continue;
    };
    let found = walk(&program);
    assert!(found.store.sites().is_empty(), "{}", path.display());
    let outcome = solve_with(&found.store, &found.known);
    assert!(
      outcome.instantiations.is_empty(),
      "{}: {:?}",
      path.display(),
      outcome.instantiations
    );
    solved_count += 1;
  }
  assert!(solved_count > examples, "only {solved_count} files parsed");
}
