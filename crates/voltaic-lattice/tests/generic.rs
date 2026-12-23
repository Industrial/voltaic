//! Generic functions: a written signature's type variables are a scheme,
//! instantiated afresh at each use.
//!
//! Plan 105's leaf-conflict-fix. A generic function used to be one monomorphic
//! global whose `A`, `B` and `E` were rigid names, so a caller whose arguments
//! Lattice could not type unified its own ascription against the callee's
//! variables and raised a false `VLT1004` — while a caller whose arguments
//! *were* typed failed the call silently, which hid real contradictions too.
//! The specialiser made it common, because every copy it writes is generic.
//!
//! Every fixture is a file under `tests/generic/`.

use std::path::PathBuf;

use voltaic_ast::Program;
use voltaic_lattice::{Outcome, Report, solve_with, walk};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> Program {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/generic")
    .join(format!("{name}.vlt.md"));
  let source = read_page(&path).expect("the fixture should be readable");
  parse_source(&source).expect("the fixture should parse")
}

fn solved(name: &str) -> (Report, Outcome) {
  let found = walk(&fixture(name));
  let outcome = solve_with(&found.store, &found.known);
  (found, outcome)
}

#[test]
fn a_call_with_untyped_arguments_is_not_a_contradiction() {
  let (found, outcome) = solved("untyped_arguments");
  let contradictions = outcome.contradictions(&found.store);
  assert!(contradictions.is_empty(), "{contradictions:#?}");
}

/// `nested` has no signature, so only the call can type it: `wrap`'s `A` is
/// `Option<u8>` here, and the `u8` at `small`'s own call does not leak into it.
#[test]
fn a_generic_call_passes_its_argument_type_through() {
  let (found, outcome) = solved("untyped_arguments");
  let nested = found.find("nested").expect("the definition");
  assert_eq!(
    nested.judged(&outcome).to_string(),
    "u8 -> Option<Option<u8>>"
  );
}

#[test]
fn a_genuine_contradiction_through_a_generic_call_is_still_reported() {
  let (found, outcome) = solved("genuine_conflict");
  let contradictions = outcome.contradictions(&found.store);
  assert_eq!(contradictions.len(), 1, "{contradictions:#?}");
  let wrong = found.find("wrong").expect("the definition");
  let at = found
    .store
    .at(contradictions[0].at)
    .expect("the failing constraint")
    .provenance
    .span;
  assert!(
    wrong.span.0 <= at.0 && at.1 <= wrong.span.1,
    "the contradiction should be inside `wrong`, at {at:?}"
  );
}

/// Issue #620. A number, a `bool`, a `char` and a `str` are never one
/// another, behind a reference or not, so a conflict between two of them is
/// the program's wherever it surfaces: at a call, at an ascription whose
/// other side is a `&str`, in arithmetic.
#[test]
fn a_conflict_between_two_scalars_is_the_programs_own() {
  let (found, outcome) = solved("scalar_conflict");
  let contradictions = outcome.contradictions(&found.store);
  assert_eq!(contradictions.len(), 3, "{contradictions:#?}");
  assert_eq!(outcome.failures.len(), 3, "{:#?}", outcome.failures);
}

/// The other side of the same rule: a reference to a number against the
/// number, a `&String` against a `&str`, and a literal against the type its
/// use asks for are none of them a contradiction.
#[test]
fn a_reference_or_a_coercion_is_not_a_scalar_conflict() {
  let (found, outcome) = solved("scalar_agreement");
  let contradictions = outcome.contradictions(&found.store);
  assert!(contradictions.is_empty(), "{contradictions:#?}");
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
