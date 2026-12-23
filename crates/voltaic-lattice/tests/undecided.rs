//! Undecided positions: a position Lattice did not settle is marked, and is
//! not printed as the hole or the first binding it happens to hold.
//!
//! Issue #628. `voltaic sig` printed `?N` for a hole an undischarged
//! obligation still constrains, which reads like a free type variable, and
//! printed the body's type where a written ascription had lost to it, which
//! reads like an inferred result. `Undecided` finds those positions and
//! `judgement` writes `_` there.
//!
//! Every fixture is a file under `tests/undecided/`.

use std::path::PathBuf;

use voltaic_ast::Program;
use voltaic_lattice::{Outcome, Report, Undecided, blanks, solve_with, walk};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> Program {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/undecided")
    .join(format!("{name}.vlt.md"));
  let source = read_page(&path).expect("the fixture should be readable");
  parse_source(&source).expect("the fixture should parse")
}

fn solved(name: &str) -> (Report, Outcome) {
  let found = walk(&fixture(name));
  let outcome = solve_with(&found.store, &found.known);
  (found, outcome)
}

fn shown(found: &Report, outcome: &Outcome, name: &str) -> String {
  let open = Undecided::of(&found.store, outcome);
  open
    .judgement(found.find(name).expect("the definition"), outcome)
    .to_string()
}

/// `text.to_uppercase ()` on an unannotated binder defers: the receiver is
/// unknown, so neither it nor the result is a type Lattice can claim.
#[test]
fn a_hole_under_a_deferred_obligation_is_marked() {
  let (found, outcome) = solved("positions");
  assert_eq!(shown(&found, &outcome, "shout"), "_ -> _");
}

/// A hole nothing constrains is a free variable, which is a result and not a
/// failure: it keeps its `?N`, and two uses of one hole stay recognisable.
#[test]
fn a_free_hole_is_not_marked() {
  let (found, outcome) = solved("positions");
  let pair = shown(&found, &outcome, "pair");
  assert!(!pair.contains('_'), "{pair}");
  assert_eq!(pair.matches('?').count(), 4, "{pair}");
}

/// The ascription says `i32` and the body bound the result to `&str` first,
/// so the ascription is the obligation that failed. The judgement used to
/// read `bool -> &str`.
#[test]
fn a_position_whose_ascription_lost_is_marked() {
  let (found, outcome) = solved("positions");
  assert_eq!(shown(&found, &outcome, "picked"), "bool -> _");
}

/// With no signature there is no written type to prefer, so a result the
/// body cannot agree on is marked as well: `double flag + "a"` is an `i32`
/// and a `&str`.
#[test]
fn a_disputed_position_with_no_signature_is_marked() {
  let (found, outcome) = solved("positions");
  assert_eq!(shown(&found, &outcome, "wide"), "i32 -> _");
}

/// A written signature whose ascription held keeps what it says, even with
/// a conflict in the body: the conflict is reported, and the position is the
/// author's, not a guess.
#[test]
fn a_written_position_that_held_is_not_marked() {
  let (found, outcome) = solved("positions");
  assert_eq!(shown(&found, &outcome, "both"), "i32 -> bool");
  assert_eq!(shown(&found, &outcome, "double"), "i32 -> i32");
}

#[test]
fn the_marks_are_counted() {
  let (found, outcome) = solved("positions");
  let open = Undecided::of(&found.store, &outcome);
  let shout = open.judgement(found.find("shout").expect("the definition"), &outcome);
  assert_eq!(blanks(&shout), 2);
  let double = open.judgement(found.find("double").expect("the definition"), &outcome);
  assert_eq!(blanks(&double), 0);
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
