//! The monad laws, checked per instance over the **specialised copies**.
//!
//! Industrial/voltaic#82, doc 103 §6.1's *"per-instance law tests"*. A
//! higher-kinded instance has no Rust counterpart: the specialiser copies each
//! template once per constructor and lowers every `do` in the copy through the
//! instance's `statement` or `closure` form (doc 103 §3–§4). So a law holds of
//! the program that runs only if it holds of those copies, and checking the
//! template, which never reaches rustc, would check nothing.
//!
//! Every fixture under `tests/laws/` is one instance and the same five
//! templates, one per side of the three laws:
//!
//! | Law | Left side | Right side |
//! |---|---|---|
//! | left identity | `left_bound`: `do { x <- pure a; f x }` | `left_applied`: `f a` |
//! | right identity | `right_bound`: `do { x <- m; pure x }` | `m` itself |
//! | associativity | `assoc_nested`: `do { y <- do { x <- m; f x }; g y }` | `assoc_flat`: `do { x <- m; y <- f x; g y }` |
//!
//! Its `main` prints one line per sample, `<law> | <left> | <right>`, and this
//! test requires the two sides to be equal. The fixture chooses the samples and
//! this file judges them, in the style of `assay laws`: the instance supplies
//! the values and the harness owns the equations, so no `.stdout` records an
//! answer that could be re-recorded wrong.

mod support;

use std::collections::{BTreeMap, BTreeSet};
use std::path::{Path, PathBuf};

/// The three laws, as each fixture spells them in its output.
const LAWS: &[&str] = &["left identity", "right identity", "associativity"];

/// Every template a fixture declares, one per side of a law that is not a
/// plain value.
const SIDES: &[&str] = &[
  "left_bound",
  "left_applied",
  "right_bound",
  "assoc_nested",
  "assoc_flat",
];

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/laws")
}

fn fixtures() -> Vec<PathBuf> {
  let mut found: Vec<PathBuf> = std::fs::read_dir(corpus())
    .expect("should read tests/laws")
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| p.extension().is_some_and(|x| x == "vlt"))
    .collect();
  found.sort();
  assert!(
    !found.is_empty(),
    "tests/laws should hold at least one instance"
  );
  found
}

fn label(source: &Path) -> String {
  source.file_name().expect("a name").to_string_lossy().into()
}

/// Every sample a run printed, grouped by law, after checking each one.
fn judged(name: &str, printed: &str) -> BTreeMap<String, Vec<String>> {
  let mut by_law: BTreeMap<String, Vec<String>> = BTreeMap::new();
  for line in printed.lines() {
    let fields: Vec<&str> = line.split(" | ").collect();
    let [law, left, right] = fields[..] else {
      panic!("{name} printed `{line}`, which is not `<law> | <left> | <right>`");
    };
    assert!(
      LAWS.contains(&law),
      "{name} printed a sample for `{law}`, which is not one of {LAWS:?}"
    );
    assert_eq!(
      left, right,
      "{name} breaks {law}: the left side is {left} and the right side is {right}"
    );
    by_law
      .entry(law.to_string())
      .or_default()
      .push(left.to_string());
  }
  by_law
}

/// Each law holds on every sample, under both lowerings, and every law is
/// sampled on more than one outcome.
///
/// The last condition is what keeps the check from being vacuous: an instance
/// whose samples all short-circuit compares `None` with `None` three times and
/// says nothing about the `bind` that runs on a `Some`.
#[test]
fn every_instance_obeys_the_three_laws() {
  if support::skip_without_rustc("every_instance_obeys_the_three_laws") {
    return;
  }
  for source in fixtures() {
    let name = label(&source);
    for (lowering, case) in [
      ("the default lowering", support::transpile_path(&source)),
      ("--verifiable", support::transpile_path_verifiable(&source)),
    ] {
      let by_law = judged(&format!("{name} under {lowering}"), &case.run());
      for law in LAWS {
        let outcomes: BTreeSet<&String> = by_law.get(*law).into_iter().flatten().collect();
        assert!(
          outcomes.len() >= 2,
          "{name} under {lowering} samples {law} on {} distinct outcome(s); \
           it needs a success and a short circuit at least",
          outcomes.len()
        );
      }
    }
  }
}

/// What ran is the copies: each side is a `__vlt_<side>_<constructor>`
/// function, and no template survives into the Rust.
///
/// Without this a fixture could satisfy the test above by having its sides
/// written out at the concrete type, and the laws would be checked against
/// code the specialiser never touched.
#[test]
fn the_laws_run_against_the_specialised_copies() {
  if support::skip_without_rustc("the_laws_run_against_the_specialised_copies") {
    return;
  }
  for source in fixtures() {
    let name = label(&source);
    let case = support::transpile_path(&source);
    let rust = &case.rust;
    for side in SIDES {
      assert!(
        rust.contains(&format!("fn __vlt_{side}_")),
        "{name} has no specialised copy of `{side}`, so that side of its law \
         did not run through the specialiser:\n{rust}"
      );
      assert!(
        !rust.contains(&format!("fn {side}(")) && !rust.contains(&format!("fn {side}<")),
        "{name} still emits the template `{side}` (doc 103 §3.4 erases it)"
      );
    }
  }
}

/// The corpus covers both lowering forms, and holds nothing but fixtures.
///
/// The two forms are separate code in the specialiser and the emitter — `?`
/// rows spliced into a body, or a right-folded `.method` chain — so a law that
/// holds of one says nothing about the other.
#[test]
fn the_corpus_covers_both_lowering_forms() {
  let mut forms = BTreeSet::new();
  for source in fixtures() {
    let text = std::fs::read_to_string(&source).expect("should read the fixture");
    for form in ["statement", "closure"] {
      if text.contains(&format!("#[voltaic::lowering({form})]"))
        || text.contains(&format!("@voltaic::lowering {form}\n"))
      {
        forms.insert(form);
      }
    }
  }
  assert_eq!(
    forms,
    BTreeSet::from(["closure", "statement"]),
    "tests/laws should hold a `statement` and a `closure` instance"
  );
  for entry in std::fs::read_dir(corpus()).expect("should read tests/laws") {
    let path = entry.expect("should read an entry").path();
    assert!(
      path.extension().is_some_and(|x| x == "vlt"),
      "{} is not a law fixture",
      path.display()
    );
  }
}
