//! What a Voltaic program **prints when it runs**, kept in files beside it.
//!
//! Plan 08 (`docs/13 - 08 - Run Expectations.md`) leaf 1. The third corpus:
//! `tests/golden/` asserts the generated text, `tests/ui/` asserts the
//! diagnostic, and this asserts the behaviour.
//!
//! A run expectation lives **beside its program**, under the same stem:
//!
//! ```text
//! examples/phase1.vlt.md         examples/phase1.stdout
//! tests/run/strings.vlt       tests/run/strings.stdout
//! ```
//!
//! Two directories, one rule. `examples/` holds the programs a reader should
//! see — AGENTS.md calls them the CI-checked source of truth for what works
//! today — and `tests/run/` holds cases too narrow to earn a place there, like
//! one lexical hazard per line. Putting the expectation beside the program
//! rather than in a parallel tree is what keeps the two from drifting, and is
//! why `examples/expressions.vlt.md` is not duplicated here: it already *is* the
//! precedence case.
//!
//! Every case is compiled by **real rustc** and executed. Doc 02 §8.1–8.2 is
//! the reason: generated text can be byte-stable and still mean the wrong
//! thing, and plan 03 proved it — `a + b;` looked right and evaluated to
//! `()`. Precedence is the sharpest case, because `2 + 3 * 4` has a correct
//! answer, and `14` distinguishes a right tree from a wrong one better than
//! reading a dump ever will.
//!
//! `VOLTAIC_UPDATE=1` re-records every `.stdout` from what the programs actually
//! printed, so a deliberate change is reviewed as a diff. Without it a
//! mismatch fails.
//!
//! A case whose output declares doc 03 §15's `#[cfg(test)]` module is **also
//! compiled as a test binary and run**. An ordinary build does not compile
//! that module at all, so until this was added the corpus checked nothing
//! about the generated tests: not that they compile, not that they pass, and
//! not that two descriptions had slugged to the same function name.

mod support;

use std::path::{Path, PathBuf};

/// Examples that cannot run, with the reason.
///
/// Mirrors `examples.rs`'s `NOT_PARSEABLE`: `lexical.vlt` exercises the lexer
/// with constructs the parser does not accept yet, so it has no behaviour to
/// assert. Listed rather than inferred from a missing `.stdout`, because
/// inferring it would make *forgetting* an expectation indistinguishable from
/// declaring one unnecessary.
const CANNOT_RUN: &[&str] = &["lexical.vlt"];

fn workspace_root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/run")
}

fn vlt_in(dir: &Path) -> Vec<PathBuf> {
  let mut found: Vec<PathBuf> = std::fs::read_dir(dir)
    .unwrap_or_else(|e| panic!("should read {}: {e}", dir.display()))
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| support::is_source(p))
    .collect();
  found.sort();
  found
}

/// Every program with a run expectation, from both directories.
fn cases() -> Vec<PathBuf> {
  let mut all = vlt_in(&workspace_root().join("examples"));
  all.retain(|p| {
    let name = p.file_name().expect("a name").to_string_lossy().to_string();
    !CANNOT_RUN.contains(&name.as_str())
  });
  all.extend(vlt_in(&corpus()));
  all
}

fn label(source: &Path) -> String {
  source.file_name().expect("a name").to_string_lossy().into()
}

/// Criteria 1 and 2: every case prints exactly what it is recorded as
/// printing.
#[test]
fn every_run_case_prints_its_expectation() {
  if support::skip_without_rustc("every_run_case_prints_its_expectation") {
    return;
  }
  let updating = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let cases = cases();
  assert!(!cases.is_empty(), "the run corpus should not be empty");

  for source in &cases {
    let name = label(source);
    let case = support::transpile_path(source);
    // Doc 03 §15's test module is `#[cfg(test)]`, so the binary above never
    // compiles it. A case that declares tests has them compiled and run
    // here — without this the corpus checked nothing at all about them.
    case.run_tests();
    let actual = case.run();
    let expected_path = support::beside(source, "stdout");

    if updating {
      std::fs::write(&expected_path, &actual).expect("should write the expectation");
      continue;
    }
    let expected = std::fs::read_to_string(&expected_path).unwrap_or_else(|e| {
      panic!("{name} has no .stdout ({e}); run with VOLTAIC_UPDATE=1 to record one")
    });
    assert_eq!(
      actual, expected,
      "{name} printed something other than its expectation; \
       re-run with VOLTAIC_UPDATE=1 if the change was deliberate"
    );
  }
}

/// Industrial/voltaic#66: the `--verifiable` lowering is a second way to write
/// the same program, so every run case must print the same thing under it.
///
/// This is the behavioural check on the lowering. The golden fixtures in
/// `voltaic-driver` pin its text; rustc, here, checks it compiles; and the
/// recorded `.stdout` checks it still means what the default lowering means.
/// It never rewrites an expectation: the default lowering owns those.
#[test]
fn every_run_case_prints_the_same_under_the_verifier_lowering() {
  if support::skip_without_rustc("every_run_case_prints_the_same_under_the_verifier_lowering") {
    return;
  }
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    return;
  }
  let cases = cases();
  assert!(!cases.is_empty(), "the run corpus should not be empty");

  let mut lowered = 0usize;
  for source in &cases {
    let name = label(source);
    let plain = support::transpile_path(source);
    let case = support::transpile_path_verifiable(source);
    if case.rust != plain.rust {
      lowered += 1;
    }
    let actual = case.run();
    let expected_path = support::beside(source, "stdout");
    let expected = std::fs::read_to_string(&expected_path)
      .unwrap_or_else(|e| panic!("{name} has no .stdout ({e})"));
    assert_eq!(
      actual, expected,
      "{name} prints something different under --verifiable, so the two \
       lowerings do not mean the same thing"
    );
  }
  assert!(
    lowered > 0,
    "no run case changed under --verifiable, so this test compared the \
     default lowering with itself and checked nothing"
  );
}

/// Criterion 3: no half-pairs, in either direction.
///
/// A `.stdout` with no `.vlt` is a stale expectation nothing reads. A runnable
/// program with no `.stdout` is coverage someone meant to add and did not.
///
/// Skipped under `VOLTAIC_UPDATE`, because updating is when the expectations are
/// written and this would race the test writing them.
#[test]
fn every_case_is_a_complete_pair() {
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    eprintln!("skipping every_case_is_a_complete_pair: updating creates the pairs");
    return;
  }

  for source in cases() {
    assert!(
      support::beside(&source, "stdout").exists(),
      "{} has no .stdout beside it; add one with VOLTAIC_UPDATE=1, or list the \
       program in CANNOT_RUN with a reason",
      label(&source)
    );
  }

  for dir in [workspace_root().join("examples"), corpus()] {
    for entry in std::fs::read_dir(&dir).expect("should read the directory") {
      let path = entry.expect("should read an entry").path();
      if path.extension().is_some_and(|x| x == "stdout") {
        assert!(
          support::has_source(&path),
          "{} has no .vlt beside it",
          path.display()
        );
      }
    }
  }
}

/// The corpus directory holds nothing but pairs, so a stray file cannot sit
/// there being ignored.
///
/// What `voltaic build` leaves beside a case (`.vrs`, `.vrs.map`,
/// `.skel.json`, and a `.vlt.sig` that is refreshed) is a by-product of that
/// case and is `.gitignore`d, so it is not a stray: it is accepted only while
/// its own `.vlt` is there (#618).
#[test]
fn the_corpus_holds_only_cases_and_expectations() {
  for entry in std::fs::read_dir(corpus()).expect("should read the corpus") {
    let path = entry.expect("should read an entry").path();
    let ext = path.extension().and_then(|x| x.to_str());
    assert!(
      matches!(ext, Some("vlt" | "md" | "stdout")) || is_build_product(&path),
      "{} is neither a case nor an expectation",
      path.display()
    );
  }
}

fn is_build_product(path: &Path) -> bool {
  let name = path
    .file_name()
    .and_then(|n| n.to_str())
    .unwrap_or_default();
  [".vrs.map", ".skel.json", ".vlt.md.sig", ".vlt.sig", ".vrs"]
    .iter()
    .find_map(|suffix| name.strip_suffix(suffix))
    .is_some_and(|stem| {
      path.with_file_name(format!("{stem}.vlt")).is_file()
        || path.with_file_name(format!("{stem}.vlt.md")).is_file()
    })
}

/// Criterion 4: each case explains itself in the program, and the explanation
/// reaches the generated Rust.
///
/// A `.stdout` cannot hold a comment, so the reasoning — why `2 + 3 * 4` is
/// `14` and not `20` — lives in the `.vlt`. Asserting it survives into the
/// `.vrs` exercises trivia preservation (doc 02 §10.1) on every case, free.
#[test]
fn every_case_documents_itself_and_keeps_its_comments() {
  if support::skip_without_rustc("every_case_documents_itself_and_keeps_its_comments") {
    return;
  }
  for source in cases() {
    let name = label(&source);
    let text = std::fs::read_to_string(&source).expect("should read the case");
    assert!(
      // `--`, not `#`: doc 18 §5.1 took Haskell's comment syntax, which is
      // what retired four of doc 03 §4.1's six meanings of `#`.
      // A literate case explains itself in its prose, which is every line
      // outside a block; the assertion below holds it to reaching the Rust.
      text.lines().any(|l| l.trim_start().starts_with("--")) || support::is_literate(&source),
      "{name} should explain in a comment what it is demonstrating"
    );
    assert!(
      support::transpile_path(&source).rust.contains("//"),
      "{name}'s comments should reach the generated Rust (doc 02 §10.1)"
    );
  }
}

/// Doc 103 §4.2: a `closure` instance's `do` is written as `do .method` is.
///
/// Plan 105 leaf-corpus-grammar. Running `specialised_closure` proves what it
/// prints and not which lowering printed it — a `statement` copy prints the
/// same `Some((1, 'x'))` — so the generated Rust is held to the chain that
/// `tests/golden/bind.vrs` already pins for `do .and_then`.
#[test]
fn a_closure_instance_writes_the_named_bind_chain() {
  let chain = ".and_then(move |";
  let golden = workspace_root().join("tests/golden/bind.vrs");
  let golden = std::fs::read_to_string(&golden)
    .unwrap_or_else(|e| panic!("should read {}: {e}", golden.display()));
  assert!(
    golden.contains(chain),
    "tests/golden/bind.vrs no longer writes `{chain}`, so this test compares against nothing"
  );
  let case = support::transpile_path(&corpus().join("specialised_closure.vlt.md"));
  assert!(
    case.rust.contains(chain),
    "specialised_closure's copy should be the `{chain}` chain `do .and_then` emits, got:\n{}",
    case.rust
  );
}

/// Doc 103 §6.8: a `lift` instance's `do` is one `async move` block passed to
/// the author's path, never a chain of closures and never an `async fn`.
///
/// Running `lift_instance` proves what it prints, which a `closure` instance
/// over the same `Task` would print too; this holds the Rust to the shape the
/// `fused_do` bench pair proves identical to the hand-written block. A final
/// `pure x` row is the block's value, and any other final row is awaited.
#[test]
fn a_lift_instance_writes_one_async_block_per_do() {
  let case = support::transpile_path(&corpus().join("lift_instance.vlt.md"));
  let rust = case.rust.replace(char::is_whitespace, "");
  for shape in [
    "fnpaired(x:Task<u32>,y:Task<u32>)->Task<(u32,u32)>{Task::from_future(asyncmove{leta=x.await;letb=y.await;(a,b)})}",
    "letone=Task::from_future(core::future::ready(1)).await;",
    "let__vlt_last=doubled(a+b+one).await;__vlt_last})",
    "run(Task::from_future(asyncmove{leta=ready_task(n).await;a*2}))",
  ] {
    assert!(
      rust.contains(shape),
      "lift_instance should write `{shape}`, got:\n{}",
      case.rust
    );
  }
  assert!(
    !case.rust.contains("async fn") && !case.rust.contains("move |"),
    "a `lift` instance makes no function `async` and writes no closure:\n{}",
    case.rust
  );
}

/// Doc 103 §3.4: a comment above an erased class, instance or template moves
/// to the next kept item rather than being dropped with it.
///
/// [`every_case_documents_itself_and_keeps_its_comments`] asks for *a* `//`,
/// which the file's own header satisfies; this asks for every line, and that
/// a `-- |` doc comment on an erased item did not become a `///` on another.
#[test]
fn erased_items_keep_their_comments() {
  let source = corpus().join("erased_comments.vlt");
  let text = std::fs::read_to_string(&source).expect("should read the case");
  let case = support::transpile_path(&source);
  let rust = &case.rust;
  let lost: Vec<&str> = text
    .lines()
    .filter_map(|line| line.trim_start().strip_prefix("--"))
    .map(|comment| comment.strip_prefix(" |").unwrap_or(comment).trim())
    .filter(|comment| !comment.is_empty() && !rust.contains(comment))
    .collect();
  assert!(
    lost.is_empty(),
    "erased_comments lost these comments on the way to Rust (doc 02 §10.1):\n  {}",
    lost.join("\n  ")
  );
  assert!(
    !rust.contains("///"),
    "a doc comment on an erased item should be demoted, not left documenting the next item"
  );
}

/// Industrial/voltaic#192: a comment after a block's head reaches the Rust.
///
/// The run case holds each comment on the block's first line, which is where
/// `voltaic fmt` prints it; the formatter's fixture holds the same program with
/// each comment after its head (`0 ->  -- …`, `if n > 0  -- …`), the spelling
/// the parser used to discard. Both must keep every comment, and the run case's
/// narrow `if` must not fold onto one line, which had no room for them either.
#[test]
fn comments_after_a_block_head_reach_the_rust() {
  let fmt_fixture =
    Path::new(env!("CARGO_MANIFEST_DIR")).join("../voltaic-fmt/tests/fmt/head_comments.vlt");
  for source in [corpus().join("head_comments.vlt"), fmt_fixture] {
    let text = std::fs::read_to_string(&source).expect("should read the case");
    let case = support::transpile_path(&source);
    let rust = &case.rust;
    let lost: Vec<&str> = text
      .lines()
      .filter_map(|line| line.split_once("--").map(|(_, comment)| comment.trim()))
      .filter(|comment| !comment.is_empty() && !rust.contains(comment))
      .collect();
    assert!(
      lost.is_empty(),
      "{} lost these comments on the way to Rust (doc 02 §10.1):\n  {}\n{rust}",
      source.display(),
      lost.join("\n  ")
    );
  }
}

#[test]
fn a_builds_by_products_are_accepted_only_beside_their_case() {
  let dir = workspace_root().join("target/run-by-products");
  let _ = std::fs::remove_dir_all(&dir);
  std::fs::create_dir_all(&dir).expect("should create the scratch directory");
  std::fs::write(dir.join("case.vlt"), "").expect("should write the case");
  for name in [
    "case.vrs",
    "case.vrs.map",
    "case.skel.json",
    "case.vlt.sig",
    "orphan.vrs.map",
    "case.txt",
  ] {
    std::fs::write(dir.join(name), "").expect("should write the file");
  }
  for name in ["case.vrs", "case.vrs.map", "case.skel.json", "case.vlt.sig"] {
    assert!(
      is_build_product(&dir.join(name)),
      "{name} belongs to case.vlt"
    );
  }
  for name in ["orphan.vrs.map", "case.txt"] {
    assert!(!is_build_product(&dir.join(name)), "{name} is a stray");
  }
}
