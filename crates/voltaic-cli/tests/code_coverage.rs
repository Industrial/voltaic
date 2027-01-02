//! Every diagnostic code must be reachable, and the UI corpus must reach it.
//!
//! Plan 05 (`docs/10 - 05 - Diagnostics.md`) leaf 6, and the test that gives
//! the code catalogue its teeth. A catalogue is a promise: `VLT0007` means
//! "unterminated attribute" and will go on meaning that. Two ways a promise
//! like this rots, both caught here:
//!
//! 1. A code is declared and never raised — so it means nothing, and nobody
//!    discovers that until a user greps for it.
//! 2. A code is raised but nothing pins what it prints, so a refactor can
//!    change which error a program gets and no test objects.
//!
//! The corpus is the evidence for both: a code is covered when some
//! `tests/ui/*.stderr` **or** `tests/lint/*.stderr` (or one of the corpora
//! listed in `codes_in_corpus`) contains it. Declaring a code therefore obliges the
//! author to write the program that triggers it, which is the cheapest moment
//! to find out it cannot be triggered at all.

use std::collections::BTreeSet;
use std::path::Path;
use voltaic_diag::Code;

/// Codes whose only trigger is not reachable from the language Voltaic accepts
/// *today*, with the plan that will reach them. Every entry is a debt, so the
/// list is deliberately awkward to grow: the alternative is a code catalogue
/// nobody believes.
const NOT_YET_REACHABLE: &[(Code, &str)] = &[(
  Code::ParallelEligible,
  "#528's `par` hint is `allow` by default and offered by the language server, so no \
   build prints it; `par_hint.rs` asserts it over `tests/lint/par_*`. A `.stderr` \
   reaches it when a lint level can raise it (doc 141 §8)",
)];

/// Codes the compiler no longer emits, whose variant stays and whose number is
/// never reused. Unlike `NOT_YET_REACHABLE` this is not a debt: no case can reach
/// them, by design.
const RETIRED: &[(Code, &str)] = &[
  (
    Code::ShadowedBinding,
    "VLT1003 is retired at refusal, batch 10 (#511, doc 138 §3.8): a same-depth `=` binds a \
     new name in Voltaic 4 and is no longer a warning. The variant stays because the \
     migrator's `shadow_rename` gate admits it by this code",
  ),
  (
    Code::ConstIneligible,
    "VLT0145 is retired by the owner's ruling of 2027-01-02 (#521, doc 140 §10.9): a \
     module-scope value that cannot be a `const` is VLT0150, a written module-scope `const` \
     is VLT0118, and an associated constant's value is rustc's to check. The variant stays \
     because `const_eval`'s checker still records its refusals by it before `as_value` \
     reports them as VLT0150",
  ),
];

fn codes_in_corpus() -> BTreeSet<String> {
  let root = Path::new(env!("CARGO_MANIFEST_DIR"));
  let mut found = BTreeSet::new();
  // Two corpora since plan 38, because they assert opposite things: a UI case
  // must fail to build and a lint case must succeed. A warning has no home in
  // the first, and giving it one would have cost `ui.rs` the assertion that
  // makes it useful.
  // A third since plan 100's `VLT0901`: a stale sidecar is a `voltaic fmt
  // --check` finding, not a build failure, so its case lives with `fmt_check.rs`.
  // A fourth since #45's `VLT0902`: a refused rustdoc format is a finding of
  // `sig --import`, whose case lives with `sig_import.rs`.
  // A fifth since #41 Q4: a rename refusal is a protocol error of the
  // language server, and its cases live with `rename_refusals.rs`.
  // A sixth since #58: a Kani export refusal is a finding of `build --kani`,
  // whose cases live with `kani.rs`.
  // A sixth since #43: a debugger refusal is a breakpoint `voltaic dap` cannot
  // place, or an adapter it cannot start, and its cases live with
  // `voltaic-dap/tests/proxy.rs`.
  // A sixth since #57: `voltaic lift` reports on a Rust file, and its cases
  // live with `lift.rs`.
  // Another since #534: a refused refactoring's certificate is a finding of
  // `voltaic refactor`, whose cases live with `refactor.rs`.
  // A seventh since #529: an interface file of a newer version is read beside
  // a source in scratch, and its cases live with `interface.rs`.
  for name in [
    "tests/ui",
    "tests/lint",
    "tests/fmt_check",
    "tests/rustdoc",
    "../voltaic-lsp/tests/rename/vlt",
    "tests/kani",
    "../voltaic-dap/tests/refusals",
    "tests/lift",
    "tests/refactor/refused",
    "tests/interface",
  ] {
    let dir = root.join(name);
    for entry in std::fs::read_dir(&dir).unwrap_or_else(|e| panic!("should read {name}: {e}")) {
      let path = entry.expect("should read an entry").path();
      if !path.extension().is_some_and(|x| x == "stderr") {
        continue;
      }
      let text = std::fs::read_to_string(&path).expect("should read an expectation");
      for line in text.lines() {
        // **Both severities.** A lint renders `warning[VLT1001]`, and a
        // catalogue that counted only errors would call its own first lint
        // unreachable.
        let rest = line
          .strip_prefix("error[")
          .or_else(|| line.strip_prefix("warning["));
        if let Some(rest) = rest
          && let Some(code) = rest.split(']').next()
        {
          found.insert(code.to_string());
        }
      }
    }
  }
  found
}

/// Criterion 6: every code the catalogue declares is reached by a UI case.
#[test]
fn every_code_is_reached_by_the_corpus() {
  let covered = codes_in_corpus();
  let excused: BTreeSet<String> = NOT_YET_REACHABLE
    .iter()
    .chain(RETIRED)
    .map(|(c, _)| c.text())
    .collect();

  let missing: Vec<String> = Code::all()
    .iter()
    .map(|c| c.text())
    .filter(|t| !covered.contains(t) && !excused.contains(t))
    .collect();

  assert!(
    missing.is_empty(),
    "these codes are declared but no UI case reaches them: {}\n\
     Add a `crates/voltaic-cli/tests/ui/<name>.vlt` that triggers each, or list \
     it in NOT_YET_REACHABLE with the plan that will.",
    missing.join(", ")
  );
}

/// The excuse list must not outlive its excuse: a code listed there and *also*
/// covered means the debt was paid and the entry forgotten.
#[test]
fn no_excused_code_is_actually_reachable() {
  let covered = codes_in_corpus();
  for (code, why) in NOT_YET_REACHABLE.iter().chain(RETIRED) {
    assert!(
      !covered.contains(&code.text()),
      "{} is listed as not-yet-reachable ({why}) but a UI case reaches it; \
       remove the entry",
      code.text()
    );
  }
}

/// A `.stderr` naming a code the catalogue does not declare means the code
/// came from somewhere other than `Code` — a hand-written string, most
/// likely, which is exactly what plan 05 set out to abolish.
#[test]
fn the_corpus_names_no_undeclared_code() {
  let declared: BTreeSet<String> = Code::all().iter().map(|c| c.text()).collect();
  for code in codes_in_corpus() {
    assert!(
      declared.contains(&code),
      "the corpus contains {code}, which `voltaic_diag::Code` does not declare"
    );
  }
}
