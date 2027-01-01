//! The 4.0 migrator's framework, #505 wave 2 (doc 142 §2.6).
//!
//! `voltaic_driver::migrate_text` applies a list of rewrites to one file, each
//! gated, through the page layer that maps a change in a page's Voltaic text
//! back onto its code blocks. These tests drive it with small rewrites written
//! here, each over a fixture in `tests/migrate4/`, and then run the binary with
//! the registered probe, `probe_rename`, over scratch copies:
//!
//! - `shapes.vlt.md` holds every Markdown shape a page does: a link to a doc
//!   section, a `rust` fence, a `voltaic ignore` fence, a four-backtick fence
//!   around a string with three backticks, prose that documents an item and
//!   prose that documents none. `shapes.migrated.vlt.md` is its expected text
//!   after `probe_rename`.
//! - `captured.vlt.md` already uses the probe's new name, so the alpha gate
//!   refuses the rename.
//! - `items.vlt.md` and `bounds.vlt.md` are what the gate-shape tests change.
//! - `shadow_comment.vlt.md` and `shadow_shorthand.vlt.md` are the two shapes
//!   the alpha gate first refused when the registered `shadow_rename` ran over
//!   the compiler: the new name in a comment or a string of the Rust before,
//!   and a record shorthand the rename spells in the long form. Each has its
//!   expected text beside it as `.migrated.vlt.md`.
//!   A plain `.vlt` takes the same path as a page, so the tests also write
//!   `items.vlt.md`'s Voltaic text to a scratch `.vlt` and run over that.

mod isolated_git;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

use voltaic_driver::{
  Difference, GateShape, OUTSIDE_THE_PASS, Outcome, Reads, Refusal, Rewrite, Rewritten,
  code_blocks, migrate_text, prose_of, selected, translate,
};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

/// The library tests do not compare sidecars: that is the binary's, and the
/// tests that run it read the real one.
fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

fn rewrite(
  name: &'static str,
  gate: GateShape,
  run: fn(&Path, &str) -> Result<Rewritten, Refusal>,
) -> Rewrite {
  Rewrite {
    name,
    ticket: 505,
    reads: Reads::Syntax,
    gate,
    admits: &[],
    run,
  }
}

/// The registered rewrite of this name, alone.
fn registered(name: &str) -> Vec<Rewrite> {
  selected(Some(name), None).expect("the rewrite is registered")
}

/// `shadow_rename` over a fixture: it passes its gate, and the page becomes its
/// expected text with the prose untouched.
fn shadow_renamed(name: &str) {
  let (page, outcome) = run_over(name, &registered("shadow_rename"));
  assert_eq!(outcome.stopped, None, "{name}");
  assert_eq!(outcome.applied, vec!["shadow_rename"], "{name}");
  let expected = name.replace(".vlt.md", ".migrated.vlt.md");
  assert_eq!(outcome.text, read(&fixture(&expected)), "{name}");
  assert_eq!(
    prose_of(&fixture(name), &outcome.text),
    prose_of(&fixture(name), &page),
    "{name}: the prose is untouched"
  );
}

fn text(text: String) -> Result<Rewritten, Refusal> {
  Ok(Rewritten {
    text,
    renames: Vec::new(),
    dropped: Vec::new(),
    manual: Vec::new(),
  })
}

fn run_over(name: &str, rewrites: &[Rewrite]) -> (String, Outcome) {
  let path = fixture(name);
  let page = read(&path);
  let outcome = migrate_text(&path, &page, rewrites, no_sidecar);
  (page, outcome)
}

/// A text's lines, split as the translation splits them.
fn lines(text: &str) -> Vec<&str> {
  text.split('\n').collect()
}

/// `from` replaced by `to` on every line that is not a comment, which is how
/// a well-behaved rewrite leaves a page's prose alone.
fn on_code(source: &str, from: &str, to: &str) -> String {
  let kept: Vec<String> = lines(source)
    .into_iter()
    .map(|line| {
      if line.trim_start().starts_with("--") {
        line.to_string()
      } else {
        line.replace(from, to)
      }
    })
    .collect();
  kept.join("\n")
}

fn renamed(_: &Path, source: &str) -> Result<Rewritten, Refusal> {
  Ok(Rewritten {
    text: on_code(source, "probe_local", "probe_renamed"),
    renames: vec![("probe_local".to_string(), "probe_renamed".to_string())],
    dropped: Vec::new(),
    manual: Vec::new(),
  })
}

fn doc_edited(_: &Path, source: &str) -> Result<Rewritten, Refusal> {
  text(source.replace("doubles its argument", "halves its argument"))
}

fn line_removed(_: &Path, source: &str) -> Result<Rewritten, Refusal> {
  text(source.replace("  probe_local = n + n\n", ""))
}

fn lines_added(_: &Path, source: &str) -> Result<Rewritten, Refusal> {
  text(source.replace("twice n =\n", "twice n =\n  probe_a = 1\n  probe_b = 2\n"))
}

fn refusing(_: &Path, _: &str) -> Result<Rewritten, Refusal> {
  Err(Refusal {
    line: Some(3),
    reason: "manual: the probe refuses every file".to_string(),
  })
}

fn rebodied(_: &Path, source: &str) -> Result<Rewritten, Refusal> {
  text(source.replace("twice n = n + n", "twice n = n * 2"))
}

fn reordered(_: &Path, source: &str) -> Result<Rewritten, Refusal> {
  let twice = "pub twice : u64 -> u64\ntwice n = n + n\n";
  let thrice = "pub thrice : u64 -> u64\nthrice n = n + n + n";
  text(source.replace(
    &format!("{twice}\n{thrice}"),
    &format!("{thrice}\n\n{}", twice.trim_end()),
  ))
}

fn unreadable(_: &Path, source: &str) -> Result<Rewritten, Refusal> {
  text(source.replace("twice n = n + n", "twice n = = ="))
}

fn bound_changed(_: &Path, source: &str) -> Result<Rewritten, Refusal> {
  text(source.replace("std::fmt::Display", "std::fmt::Debug"))
}

fn captured(_: &Path, source: &str) -> Result<Rewritten, Refusal> {
  Ok(Rewritten {
    text: on_code(source, "probe_local", "n"),
    renames: vec![("probe_local".to_string(), "n".to_string())],
    dropped: Vec::new(),
    manual: Vec::new(),
  })
}

fn times_two(was: &str, now: &str) -> bool {
  was.replace("n + n", "n * 2") == now
}

#[test]
fn translate_keeps_every_code_line_at_its_index() {
  let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../..");
  let listed = isolated_git::git()
    .args(["ls-files", "--", "*.vlt.md"])
    .current_dir(&root)
    .output()
    .expect("git should run");
  assert!(listed.status.success(), "git ls-files failed");
  let names = String::from_utf8_lossy(&listed.stdout).to_string();
  let mut checked = 0;
  for name in names.lines() {
    let page = read(&root.join(name));
    let voltaic = translate(&page);
    let (was, now) = (lines(&page), lines(&voltaic));
    assert_eq!(
      was.len(),
      now.len(),
      "{name}: the translation has another line count"
    );
    for (start, end) in code_blocks(&page) {
      assert_eq!(
        was[start..end],
        now[start..end],
        "{name}: a code line moved"
      );
    }
    checked += 1;
  }
  assert!(checked > 100, "only {checked} pages were found");
}

#[test]
fn a_rewrite_on_a_page_changes_its_code_and_leaves_its_prose_byte_identical() {
  let (page, outcome) = run_over(
    "shapes.vlt.md",
    &[rewrite("renamed", GateShape::AlphaIdentical, renamed)],
  );
  assert_eq!(outcome.stopped, None);
  assert_eq!(outcome.applied, vec!["renamed"]);
  let path = fixture("shapes.vlt.md");
  assert_eq!(outcome.text, read(&fixture("shapes.migrated.vlt.md")));
  assert_eq!(prose_of(&path, &page), prose_of(&path, &outcome.text));
  assert!(
    prose_of(&path, &page)
      .iter()
      .any(|line| line.contains("probe_local"))
  );
}

#[test]
fn a_rewrite_that_edits_a_doc_comment_is_refused_and_the_page_untouched() {
  let (page, outcome) = run_over(
    "shapes.vlt.md",
    &[rewrite("doc_edited", GateShape::Identical, doc_edited)],
  );
  let stopped = outcome.stopped.expect("the edit should be refused");
  assert_eq!(stopped.rewrite, "doc_edited");
  assert!(
    stopped.refusal.reason.contains("ProseTouched"),
    "{}",
    stopped.refusal.reason
  );
  let at = lines(&page)
    .iter()
    .position(|line| line.contains("doubles its argument"))
    .expect("the fixture documents twice");
  let line = stopped.refusal.line.expect("a prose refusal names a line");
  assert!(
    line.abs_diff(at + 1) <= 2,
    "refused at {line}, documented at {}",
    at + 1
  );
  assert_eq!(outcome.text, page);
}

#[test]
fn a_rewrite_that_removes_a_line_splices_at_the_right_place() {
  let (page, outcome) = run_over(
    "shapes.vlt.md",
    &[rewrite("line_removed", GateShape::Tests, line_removed)],
  );
  assert_eq!(outcome.stopped, None);
  let expected: Vec<&str> = lines(&page)
    .into_iter()
    .filter(|line| *line != "  probe_local = n + n")
    .collect();
  assert_eq!(lines(&outcome.text), expected);
}

#[test]
fn a_rewrite_that_adds_lines_splices_at_the_right_place() {
  let (page, outcome) = run_over(
    "shapes.vlt.md",
    &[rewrite("lines_added", GateShape::Tests, lines_added)],
  );
  assert_eq!(outcome.stopped, None);
  // The added lines join the run of bindings below them, so the page layer lays
  // them out as the formatter would, aligned with `probe_local` (doc 142 §4.1).
  let mut expected: Vec<&str> = Vec::new();
  for line in lines(&page) {
    expected.push(line);
    if line == "twice n =" {
      expected.extend(["  probe_a     = 1", "  probe_b     = 2"]);
    }
  }
  assert_eq!(lines(&outcome.text), expected);
}

#[test]
fn a_refusal_writes_the_prefix_that_passed_and_names_the_rewrite() {
  let (_, outcome) = run_over(
    "shapes.vlt.md",
    &[
      rewrite("renamed", GateShape::AlphaIdentical, renamed),
      rewrite("refusing", GateShape::Identical, refusing),
      rewrite("lines_added", GateShape::Tests, lines_added),
    ],
  );
  assert_eq!(outcome.text, read(&fixture("shapes.migrated.vlt.md")));
  assert_eq!(outcome.applied, vec!["renamed"]);
  let stopped = outcome.stopped.expect("the second rewrite refuses");
  assert_eq!(stopped.rewrite, "refusing");
  assert_eq!(stopped.refusal.line, Some(3));
}

#[test]
fn an_already_migrated_page_gates_against_itself() {
  let (page, outcome) = run_over("shapes.migrated.vlt.md", OUTSIDE_THE_PASS);
  assert_eq!(outcome.stopped, None);
  assert!(outcome.applied.is_empty());
  assert_eq!(outcome.text, page);
}

#[test]
fn shadow_rename_is_first_in_the_default_pass() {
  let pass = selected(None, None).expect("the default pass");
  assert_eq!(
    pass.first().map(|rewrite| rewrite.name),
    Some("shadow_rename")
  );
}

/// Doc 142 §3.1: rows 1 to 21, in that order, as batches 3 to 5 registered them.
#[test]
fn the_default_pass_follows_doc_142s_order() {
  let pass = selected(None, None).expect("the default pass");
  let names: Vec<&str> = pass.iter().map(|rewrite| rewrite.name).collect();
  assert_eq!(
    names,
    [
      "shadow_rename",
      "reassign",
      "macro_call",
      "words",
      "lambda",
      "bang_call",
      "unit_tail",
      "operator",
      "synonym",
      "over",
      "dotted",
      "record",
      "newtype",
      "arrow_type",
      "headers",
      "given",
      "hatch",
      "with",
      "propagate",
      "propagate_default",
      "borrow",
      "mut",
      "move",
      "async",
      "const"
    ]
  );
}

#[test]
fn the_alpha_gate_ignores_the_new_name_in_a_comment_or_a_string() {
  shadow_renamed("shadow_comment.vlt.md");
}

#[test]
fn the_alpha_gate_reads_a_record_shorthand_as_its_long_form() {
  shadow_renamed("shadow_shorthand.vlt.md");
}

#[test]
fn the_identical_shape_refuses_a_changed_body_and_a_rename() {
  let (_, changed) = run_over(
    "items.vlt.md",
    &[rewrite("rebodied", GateShape::Identical, rebodied)],
  );
  assert!(changed.stopped.is_some());
  let (_, renaming) = run_over(
    "shapes.vlt.md",
    &[rewrite("renamed", GateShape::Identical, renamed)],
  );
  assert!(
    renaming.stopped.is_some(),
    "byte identity does not forgive a rename"
  );
}

#[test]
fn the_alpha_shape_refuses_a_rename_that_captures() {
  let (page, outcome) = run_over(
    "shapes.vlt.md",
    &[rewrite("captured", GateShape::AlphaIdentical, captured)],
  );
  let stopped = outcome
    .stopped
    .expect("renaming onto `n` captures the parameter");
  assert!(
    stopped.refusal.reason.contains("capture"),
    "{}",
    stopped.refusal.reason
  );
  assert_eq!(outcome.text, page);
}

#[test]
fn the_named_difference_shape_accepts_its_difference_and_nothing_else() {
  let declared = Difference {
    name: "times two",
    accepts: times_two,
  };
  let (_, accepted) = run_over(
    "items.vlt.md",
    &[rewrite(
      "rebodied",
      GateShape::NamedDifference(declared),
      rebodied,
    )],
  );
  assert_eq!(accepted.stopped, None);
  let other = Difference {
    name: "nothing",
    accepts: |_, _| false,
  };
  let (_, refused) = run_over(
    "items.vlt.md",
    &[rewrite(
      "rebodied",
      GateShape::NamedDifference(other),
      rebodied,
    )],
  );
  assert!(refused.stopped.is_some());
}

/// #698: `ItemSet` is byte identity too, because a crossing needs its Rust
/// byte for byte (doc 142 §4.2); a reorder is refused as manual by name, and a
/// changed item by its first difference.
#[test]
fn the_item_set_shape_names_a_reorder_as_manual_and_refuses_a_changed_item() {
  let (_, moved) = run_over(
    "items.vlt.md",
    &[rewrite("reordered", GateShape::ItemSet, reordered)],
  );
  let stopped = moved.stopped.expect("a reorder should be refused");
  assert!(
    stopped
      .refusal
      .reason
      .starts_with("manual: keeps the impl order"),
    "{}",
    stopped.refusal.reason
  );
  assert!(moved.applied.is_empty());
  let (_, strict) = run_over(
    "items.vlt.md",
    &[rewrite("reordered", GateShape::Identical, reordered)],
  );
  assert!(strict.stopped.is_some());
  let (_, changed) = run_over(
    "items.vlt.md",
    &[rewrite("rebodied", GateShape::ItemSet, rebodied)],
  );
  let refused = changed.stopped.expect("a changed item should be refused");
  assert!(
    !refused.refusal.reason.starts_with("manual:"),
    "{}",
    refused.refusal.reason
  );
}

#[test]
fn the_bounds_shape_refuses_a_changed_bound() {
  let (page, outcome) = run_over(
    "bounds.vlt.md",
    &[rewrite(
      "bound_changed",
      GateShape::BoundsHoisted,
      bound_changed,
    )],
  );
  assert!(outcome.stopped.is_some());
  assert_eq!(outcome.text, page);
}

#[test]
fn the_tests_shape_accepts_a_changed_body_and_refuses_unreadable_source() {
  let (_, changed) = run_over(
    "items.vlt.md",
    &[rewrite("rebodied", GateShape::Tests, rebodied)],
  );
  assert_eq!(changed.stopped, None);
  let (page, broken) = run_over(
    "items.vlt.md",
    &[rewrite("unreadable", GateShape::Tests, unreadable)],
  );
  assert!(broken.stopped.is_some());
  assert_eq!(broken.text, page);
}

/// A fresh scratch directory for one binary test.
fn scratch(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-migrate4-{tag}-{}", std::process::id()));
  std::fs::remove_dir_all(&dir).ok();
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  dir
}

fn copied(dir: &Path, name: &str) -> PathBuf {
  let to = dir.join(name);
  std::fs::copy(fixture(name), &to).expect("should copy the fixture");
  to
}

fn voltaic(args: &[&str], dir: &Path) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .current_dir(dir)
    .output()
    .expect("should run the voltaic binary")
}

#[test]
fn a_plain_vlt_takes_the_same_path() {
  let dir = scratch("plain");
  let plain = dir.join("items.vlt");
  std::fs::write(&plain, translate(&read(&fixture("items.vlt.md")))).expect("should write");
  let source = read(&plain);
  let moved = migrate_text(
    &plain,
    &source,
    &[rewrite("reordered", GateShape::ItemSet, reordered)],
    no_sidecar,
  );
  let reorder = moved.stopped.expect("a reorder should be refused");
  assert!(
    reorder
      .refusal
      .reason
      .starts_with("manual: keeps the impl order")
  );
  assert_eq!(moved.text, source);
  let refused = migrate_text(
    &plain,
    &source,
    &[rewrite("rebodied", GateShape::Identical, rebodied)],
    no_sidecar,
  );
  assert!(refused.stopped.is_some());
  std::fs::remove_dir_all(&dir).ok();
}

#[test]
fn migrate_runs_the_probe_over_a_page_and_writes_its_code_alone() {
  let dir = scratch("page");
  let page = copied(&dir, "shapes.vlt.md");
  let out = voltaic(
    &["migrate", "--only", "probe_rename", "shapes.vlt.md"],
    &dir,
  );
  let stdout = String::from_utf8_lossy(&out.stdout);
  assert!(
    out.status.success(),
    "{stdout}{}",
    String::from_utf8_lossy(&out.stderr)
  );
  assert!(stdout.contains("probe_rename"), "{stdout}");
  assert_eq!(read(&page), read(&fixture("shapes.migrated.vlt.md")));
  let again = voltaic(
    &["migrate", "--only", "probe_rename", "shapes.vlt.md"],
    &dir,
  );
  assert!(again.status.success());
  assert_eq!(read(&page), read(&fixture("shapes.migrated.vlt.md")));
  std::fs::remove_dir_all(&dir).ok();
}

#[test]
/// Since batch 4 registered `propagate` (doc 142 §3.1 row 16), the default pass arms
/// every file it reaches with `@!voltaic::propagate`, and since #513's flip
/// `propagate_default` deletes the attribute again right after, so a page no other
/// rewrite touches comes out as it went in.
fn migrate_with_no_flag_leaves_a_page_no_other_rewrite_changes() {
  let dir = scratch("default");
  let page = copied(&dir, "shapes.vlt.md");
  let out = voltaic(&["migrate", "."], &dir);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stdout)
  );
  assert_eq!(read(&page), read(&fixture("shapes.vlt.md")));
  std::fs::remove_dir_all(&dir).ok();
}

#[test]
fn migrate_names_the_rewrite_that_refused_and_leaves_the_page() {
  let dir = scratch("refused");
  let page = copied(&dir, "captured.vlt.md");
  let out = voltaic(
    &["migrate", "--only", "probe_rename", "captured.vlt.md"],
    &dir,
  );
  let stdout = String::from_utf8_lossy(&out.stdout);
  assert!(!out.status.success(), "{stdout}");
  assert!(stdout.contains("`probe_rename` refused"), "{stdout}");
  assert_eq!(read(&page), read(&fixture("captured.vlt.md")));
  std::fs::remove_dir_all(&dir).ok();
}

#[test]
fn migrate_refuses_an_unknown_rewrite() {
  let dir = scratch("unknown");
  copied(&dir, "shapes.vlt.md");
  let out = voltaic(
    &["migrate", "--only", "no_such_rewrite", "shapes.vlt.md"],
    &dir,
  );
  assert!(!out.status.success());
  assert!(String::from_utf8_lossy(&out.stderr).contains("no 4.0 rewrite is named"));
  std::fs::remove_dir_all(&dir).ok();
}

/// A token rewrite of batch 3 over its fixture: it passes its gate, and the page
/// becomes its expected text with the prose untouched.
fn respelled_by(rewrite: &str, name: &str) {
  let (page, outcome) = run_over(name, &registered(rewrite));
  assert_eq!(outcome.stopped, None, "{name}");
  assert_eq!(outcome.applied, vec![rewrite], "{name}");
  let expected = name.replace(".vlt.md", ".migrated.vlt.md");
  assert_eq!(outcome.text, read(&fixture(&expected)), "{name}");
  assert_eq!(
    prose_of(&fixture(name), &outcome.text),
    prose_of(&fixture(name), &page),
    "{name}: the prose is untouched"
  );
}

/// #513 (doc 140 §7.4): at refusal the attribute `propagate` wrote says nothing, so
/// `propagate_default` deletes it, and the Rust is the same.
#[test]
fn propagate_default_deletes_the_attribute() {
  respelled_by("propagate_default", "propagate_default/armed.vlt.md");
}

/// #505: the attribute alone in its own code block. The blank line after it is
/// the block's closing fence on the page's translation, so only the attribute's
/// line goes, and the block is left empty rather than the page refused.
#[test]
fn propagate_default_deletes_an_attribute_alone_in_its_block() {
  respelled_by("propagate_default", "propagate_default/alone.vlt.md");
}

/// #513: a file written for 4.0 that still writes `?` where the default supplies it,
/// `(halved h)?` and `(~halved n)?`, loses both with the Rust unchanged, and keeps the
/// one on a statement, whose value 4.0 does not propagate.
#[test]
fn propagate_default_deletes_the_question_marks_the_default_supplies() {
  respelled_by("propagate_default", "propagate_default/supplied.vlt.md");
}

/// #510 (doc 139 §7.4): `name! \-> a \-> b` becomes `name a b`, bracketing an
/// argument that is not an atom; `println!` becomes `print`; a block argument
/// below the call is written after `$`.
#[test]
fn macro_call_respells_macro_calls_as_function_calls() {
  respelled_by("macro_call", "macro_call/calls.vlt.md");
}

/// #509 (doc 139 §6.4): a call whose only argument is a spaced `()` becomes a `!`
/// call, and `pair v.len () 3`, whose `()` is a unit argument, is left alone.
#[test]
fn bang_call_respells_no_argument_calls_and_leaves_unit_arguments() {
  respelled_by("bang_call", "bang_call/calls.vlt.md");
}

/// The migrated texts are fixpoints: each rewrite, run again over its own output,
/// changes nothing.
#[test]
fn the_token_rewrites_are_idempotent() {
  for (rewrite, name) in [
    ("macro_call", "macro_call/calls.migrated.vlt.md"),
    ("bang_call", "bang_call/calls.migrated.vlt.md"),
    ("bang_call", "bang_call/cursor.migrated.vlt.md"),
  ] {
    let (page, outcome) = run_over(name, &registered(rewrite));
    assert_eq!(outcome.stopped, None, "{name}");
    assert_eq!(outcome.text, page, "{name}");
  }
}

/// The three shapes batch 3's dry run found the 4.0 spelling reading
/// differently: a printing macro and a clock read inside a function, whose
/// effect row the sidecar records, and a ladder whose rows test one call.
#[test]
fn the_token_rewrites_keep_effects_and_ladders() {
  respelled_by("macro_call", "macro_call/effects.vlt.md");
  respelled_by("bang_call", "bang_call/effects.vlt.md");
  respelled_by("bang_call", "bang_call/ladder.vlt.md");
}

/// A cursor loop the parser folded into a `for` holds neither its `.next ()`
/// nor an `.into_iter ()` after its source, and both are respelled from it.
#[test]
fn bang_call_respells_the_calls_of_a_folded_cursor_loop() {
  respelled_by("bang_call", "bang_call/cursor.vlt.md");
}

/// #509's fallback, flipped at refusal: a bare `name!` the compiler knows
/// neither as a function nor as a macro is the call, so `counter ()` from a
/// `rust` block is respelled `counter!`, and `.must` becomes `.must!`.
#[test]
fn bang_call_respells_an_unknown_name_and_must() {
  respelled_by("bang_call", "bang_call/fallback.vlt.md");
}

/// The binary runs each token rewrite over its fixtures with the real sidecar
/// gate, which the library tests above leave out: the respelled file must keep
/// its inferred signatures, effect rows included.
#[test]
fn the_token_rewrites_keep_the_sidecar() {
  for (rewrite, name) in [
    ("macro_call", "calls"),
    ("macro_call", "effects"),
    ("bang_call", "calls"),
    ("bang_call", "effects"),
    ("bang_call", "ladder"),
  ] {
    let dir = scratch(&format!("{rewrite}-{name}"));
    let page = format!("{name}.vlt.md");
    let from = fixture(&format!("{rewrite}/{page}"));
    std::fs::copy(&from, dir.join(&page)).expect("should copy the fixture");
    let out = voltaic(&["migrate", "--only", rewrite, &page], &dir);
    let stdout = String::from_utf8_lossy(&out.stdout);
    assert!(out.status.success(), "{rewrite} {name}: {stdout}");
    assert_eq!(
      read(&dir.join(&page)),
      read(&fixture(&format!("{rewrite}/{name}.migrated.vlt.md"))),
      "{rewrite} {name}"
    );
    std::fs::remove_dir_all(&dir).ok();
  }
}

/// #512 (doc 141 §1.7): every `::` outside a `rust` block, a macro body and a
/// string's text becomes `.`, and nothing else changes; the gate holds the Rust
/// byte-identical.
#[test]
fn dotted_respells_every_path_separator() {
  respelled_by("dotted", "dotted/paths.vlt.md");
  let (page, outcome) = run_over("dotted/paths.migrated.vlt.md", &registered("dotted"));
  assert_eq!(outcome.stopped, None);
  assert_eq!(outcome.text, page, "the respelled page is a fixpoint");
}

/// The manual case of doc 141 §1.7: a respelled head that is a local and also a
/// module the file claims would be `VLT0502`, so the file is refused by name and
/// left as it was.
#[test]
fn dotted_refuses_a_head_that_would_collide() {
  let (page, outcome) = run_over("dotted/collision.vlt.md", &registered("dotted"));
  let stopped = outcome.stopped.expect("the collision is refused");
  assert_eq!(stopped.rewrite, "dotted");
  assert!(
    stopped.refusal.reason.contains("VLT0502"),
    "{}",
    stopped.refusal.reason
  );
  assert_eq!(outcome.text, page);
}

/// The binary runs `dotted` with the real sidecar gate: the respelled page keeps
/// its inferred signatures.
#[test]
fn dotted_keeps_the_sidecar() {
  let dir = scratch("dotted-paths");
  std::fs::copy(fixture("dotted/paths.vlt.md"), dir.join("paths.vlt.md"))
    .expect("should copy the fixture");
  let out = voltaic(&["migrate", "--only", "dotted", "paths.vlt.md"], &dir);
  let stdout = String::from_utf8_lossy(&out.stdout);
  assert!(out.status.success(), "{stdout}");
  assert_eq!(
    read(&dir.join("paths.vlt.md")),
    read(&fixture("dotted/paths.migrated.vlt.md"))
  );
  std::fs::remove_dir_all(&dir).ok();
}

/// #799: a crate head no `Cargo.toml` above the file names is refused, and named
/// with `--crates` it is read as a dependency and respelled.
#[test]
fn dotted_reads_the_crates_named_on_the_command_line() {
  let dir = scratch("dotted-crates");
  std::fs::copy(
    fixture("dotted/crate_head.vlt.md"),
    dir.join("crate_head.vlt.md"),
  )
  .expect("should copy the fixture");
  let unnamed = voltaic(&["migrate", "--only", "dotted", "crate_head.vlt.md"], &dir);
  assert!(!unnamed.status.success());
  assert_eq!(
    read(&dir.join("crate_head.vlt.md")),
    read(&fixture("dotted/crate_head.vlt.md"))
  );
  let named = voltaic(
    &[
      "migrate",
      "--only",
      "dotted",
      "--crates",
      "up",
      "crate_head.vlt.md",
    ],
    &dir,
  );
  let stdout = String::from_utf8_lossy(&named.stdout);
  assert!(named.status.success(), "{stdout}");
  assert_eq!(
    read(&dir.join("crate_head.vlt.md")),
    read(&fixture("dotted/crate_head.migrated.vlt.md"))
  );
  std::fs::remove_dir_all(&dir).ok();
}

/// #799: a file that does not build alone is respelled when its diagnostics are
/// the same before and after, and the run says it is for review.
#[test]
fn dotted_respells_a_file_that_does_not_build_alone_for_review() {
  let dir = scratch("dotted-unbuilt");
  std::fs::copy(fixture("dotted/unbuilt.vlt.md"), dir.join("unbuilt.vlt.md"))
    .expect("should copy the fixture");
  let out = voltaic(&["migrate", "--only", "dotted", "unbuilt.vlt.md"], &dir);
  let stdout = String::from_utf8_lossy(&out.stdout);
  assert!(out.status.success(), "{stdout}");
  assert!(
    stdout.contains("review: the file does not build alone (VLT0128 first)"),
    "{stdout}"
  );
  assert_eq!(
    read(&dir.join("unbuilt.vlt.md")),
    read(&fixture("dotted/unbuilt.migrated.vlt.md"))
  );
  std::fs::remove_dir_all(&dir).ok();
}

/// The `path` of each file a `--dry-run --json` report lists.
fn reported(out: &Output) -> Vec<String> {
  let report: serde_json::Value = serde_json::from_slice(&out.stdout).unwrap_or_else(|e| {
    panic!(
      "no JSON report ({e}): {}",
      String::from_utf8_lossy(&out.stderr)
    )
  });
  report["files"]
    .as_array()
    .expect("the report lists files")
    .iter()
    .map(|file| file["path"].as_str().expect("a path").to_string())
    .collect()
}

/// #699: a crate whose `seed/GENERATION` line reads `g4` has crossed, so a run
/// over a directory leaves its files out (doc 142 §4.3: it dry-runs to
/// nothing), and a file named on the command line is still migrated.
#[test]
fn a_crossed_crate_is_left_out_of_a_directory_but_not_a_named_file() {
  let dir = scratch("crossed");
  std::fs::create_dir_all(dir.join("seed")).expect("should create seed/");
  std::fs::copy(fixture("crossed/GENERATION"), dir.join("seed/GENERATION"))
    .expect("should copy the generation list");
  for name in ["crossed", "pending"] {
    let vlt = dir.join("crates").join(name).join("vlt");
    std::fs::create_dir_all(&vlt).expect("should create the crate");
    std::fs::copy(fixture("shapes.vlt.md"), vlt.join("shapes.vlt.md"))
      .expect("should copy the page");
  }
  let walked = voltaic(&["migrate", "--dry-run", "--json", "crates"], &dir);
  assert_eq!(
    reported(&walked),
    vec!["crates/pending/vlt/shapes.vlt.md".to_string()]
  );
  let named = "crates/crossed/vlt/shapes.vlt.md";
  let explicit = voltaic(&["migrate", "--dry-run", "--json", named], &dir);
  assert_eq!(reported(&explicit), vec![named.to_string()]);
  std::fs::remove_dir_all(&dir).ok();
}

/// #746: a file whose 4.0 rewrites before a refusal were written is partly
/// migrated, not "refused and left untouched". `headers/attributed.vlt.md` takes
/// `macro_call` and `dotted`, then `headers` refuses it as manual; the summary
/// counts it apart from both the written and the untouched files. The whole
/// report is `headers/attributed.stdout`.
#[test]
fn a_file_written_up_to_a_refusal_is_counted_as_partly_migrated() {
  let dir = scratch("partly");
  std::fs::copy(
    fixture("headers/attributed.vlt.md"),
    dir.join("attributed.vlt.md"),
  )
  .expect("should copy the fixture");
  let out = voltaic(&["migrate", "attributed.vlt.md"], &dir);
  let stdout = String::from_utf8_lossy(&out.stdout).to_string();
  assert!(!out.status.success(), "{stdout}");
  assert_ne!(
    read(&dir.join("attributed.vlt.md")),
    read(&fixture("headers/attributed.vlt.md")),
    "the rewrites before the refusal are written"
  );
  let expected = fixture("headers/attributed.stdout");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &stdout).expect("should write the expectation");
    panic!("updated {} — review the diff", expected.display());
  }
  assert_eq!(stdout, read(&expected));
  std::fs::remove_dir_all(&dir).ok();
}
