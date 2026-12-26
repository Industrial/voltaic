//! #528: the `par` hint and its code action, over the wire. A child of
//! `session.rs`, whose `Session` and helpers it uses, kept apart for
//! `line_cap.rs`.

use super::*;

/// The lint corpus case the hint offers, read as a page (doc 141 §8.4).
const ELIGIBLE: &str = "crates/voltaic-cli/tests/lint/par_eligible.vlt.md";

/// The case where the hint is withheld because the body prints.
const WITH_IO: &str = "crates/voltaic-cli/tests/lint/par_io.vlt.md";

fn par_hints(published: &PublishDiagnosticsParams) -> Vec<&lsp_types::Diagnostic> {
  published
    .diagnostics
    .iter()
    .filter(|d| d.code == Some(lsp_types::NumberOrString::String("VLT1007".to_string())))
    .collect()
}

/// The hint is published at `Hint` severity on the comprehension, and its one
/// action inserts `par ` before the `[`.
#[test]
fn the_par_hint_is_a_hint_and_its_action_inserts_par() {
  let session = Session::start();
  let source = fixture(ELIGIBLE);
  session.open(&page(), &source);
  let published = session.diagnostics();
  let hints = par_hints(&published);
  assert_eq!(hints.len(), 1, "one eligible comprehension: {published:?}");
  assert_eq!(hints[0].severity, Some(lsp_types::DiagnosticSeverity::HINT));
  let start = hints[0].range.start;
  let actions = actions_at(&session, 1, start);
  let offered: Vec<_> = actions
    .iter()
    .filter(
      |a| matches!(a, lsp_types::CodeActionOrCommand::CodeAction(c) if c.title.contains("par")),
    )
    .collect();
  assert_eq!(offered.len(), 1, "one action on the hint: {actions:?}");
  let after = applied(&source, offered[0]);
  assert!(
    after.contains("scores = par [score s + offset | s in starts]"),
    "the action writes `par ` before the `[`:\n{after}"
  );
}

/// A body `par` would refuse is neither hinted nor offered.
#[test]
fn a_body_with_io_gets_no_par_hint() {
  let session = Session::start();
  session.open(&page(), &fixture(WITH_IO));
  let published = session.diagnostics();
  assert!(par_hints(&published).is_empty(), "{published:?}");
}
