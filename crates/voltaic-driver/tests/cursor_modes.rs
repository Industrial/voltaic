//! Ownership modes, inferred, against the modes the author wrote in the
//! compiler own cursor.vlt, frozen with its annotations as tests/key/cursor_annotated.vlt.
//!
//! Plan 96 (`docs/94 - 96 - Mode Inference.md`) leaves 1–3, and §3's proof
//! target: twelve members plus two constructors, every receiver hand-annotated,
//! and the annotations are **not uniform** — four mutate and eight do not. So a
//! pass that returned `shared` everywhere or `owned` everywhere would score
//! eight or four rather than looking plausible. Doc 90 §1.4: a disagreement here
//! is a Lattice bug.
//!
//! These tests lived in `voltaic-lattice/tests/modes.rs` until plan 98 deleted
//! the `instance` header (Industrial/voltaic#31). `cursor.vlt` now writes its
//! members as receiver equations, `bump (self Cursor) = …`, which become members
//! only when `attach` places them — and `attach` is the driver's. Lattice sees
//! the settled program in the compiler, so these tests settle it too.

use voltaic_driver::settle_members;
use voltaic_lattice::{Mode, walk};
use voltaic_parser::parse_source;

fn report_of(path: &str) -> voltaic_lattice::Report {
  let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../..");
  let source = std::fs::read_to_string(root.join(path)).expect("should read the corpus file");
  let mut program = parse_source(&source).expect("the corpus should parse");
  settle_members(&mut program);
  walk(&program)
}

/// Criterion 1: every inferred mode agrees with the one the author wrote.
#[test]
fn every_inferred_mode_agrees_with_cursor_vlt() {
  let report = report_of("crates/voltaic-driver/tests/key/cursor_annotated.vlt");
  assert!(
    report.definitions.len() >= 14,
    "cursor.vlt should contribute at least fourteen definitions, found {}",
    report.definitions.len()
  );

  // Receivers only — see `a_by_value_copy_parameter_may_legitimately_infer_shared`
  // for why an ordinary parameter is not a sharp oracle.
  let mut checked = 0;
  let mut wrong = Vec::new();
  for definition in &report.definitions {
    for (name, written) in &definition.written_modes {
      if name != "self" {
        continue;
      }
      let Some((_, inferred)) = definition.modes.iter().find(|(n, _)| n == name) else {
        continue;
      };
      checked += 1;
      if inferred != written {
        wrong.push(format!(
          "  {}'s receiver: wrote {written}, inferred {inferred}",
          definition.name
        ));
      }
    }
  }

  assert!(checked >= 12, "only {checked} receivers were comparable");
  assert!(
    wrong.is_empty(),
    "inference contradicted the author on {} of {checked} receivers. \
     A disagreement is a Lattice bug, not a user error (doc 90 §1.4):\n{}",
    wrong.len(),
    wrong.join("\n")
  );
}

/// An ordinary by-value parameter is **not** a sharp oracle, and this records why.
///
/// `slice : Span -> &self -> &'a str` takes its `span` by value, so the written
/// mode is `owned`; inference says `shared`, because the body only reads it. Both
/// are correct: `Span` is `Copy`, so the author's choice between `Span` and
/// `&Span` was free, and `shared` is the *least* mode the uses permit — which is
/// precisely what doc 86 §6.1 asks the solve to find.
///
/// Telling "the author had a free choice" from "the author's choice was forced"
/// needs to know whether the type is `Copy`, which needs a declaration
/// environment — the same thing `Member` is waiting on in row 98. Until then the
/// oracle is the receivers, where `&self` versus `&mut self` is forced by the
/// body and there is a single right answer.
#[test]
fn a_by_value_copy_parameter_may_legitimately_infer_shared() {
  let report = report_of("crates/voltaic-driver/tests/key/cursor_annotated.vlt");
  let slice = report.find("slice").expect("slice should be found");

  let written = slice
    .written_modes
    .iter()
    .find(|(n, _)| n == "span")
    .map(|(_, m)| *m);
  let inferred = slice
    .modes
    .iter()
    .find(|(n, _)| n == "span")
    .map(|(_, m)| *m);

  assert_eq!(
    written,
    Some(Mode::Owned),
    "the author wrote `Span`, by value"
  );
  assert_eq!(
    inferred,
    Some(Mode::Shared),
    "and inference finds the least mode the body's uses permit"
  );
  assert!(
    inferred < written,
    "the divergence is always in this direction: inference cannot be stricter \
     than the author, only cheaper"
  );
}

/// The annotations are not uniform, which is what makes the above a real test.
#[test]
fn the_answer_key_is_mixed_rather_than_all_one_mode() {
  let report = report_of("crates/voltaic-driver/tests/key/cursor_annotated.vlt");
  let written: Vec<Mode> = report
    .definitions
    .iter()
    .flat_map(|d| d.written_modes.iter().map(|(_, m)| *m))
    .collect();

  let shared = written.iter().filter(|m| **m == Mode::Shared).count();
  let unique = written.iter().filter(|m| **m == Mode::Unique).count();
  assert!(
    shared >= 2 && unique >= 2,
    "cursor.vlt should carry both shared and unique receivers, \
     found {shared} shared and {unique} unique — if this ever becomes uniform, \
     `every_inferred_mode_agrees_with_cursor_vlt` stops being evidence"
  );
}
