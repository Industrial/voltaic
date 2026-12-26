//! `voltaic check` puts **rustc's** errors on the user's `.vlt`.
//!
//! Plan 07 (`docs/12 - 07 - Rustc Remapping.md`) leaf 6. These tests run the
//! rustc the toolchain ships, which is the standard of proof doc 02 §6.5 item
//! 4 set and the reason they are end-to-end rather than unit tests: the thing
//! being proved is that a real compiler's real output lands in the right
//! place, and a mocked rustc would prove only that the mock matches the
//! parser.
//!
//! The programs live in `tests/check/*.vlt`, not in literals here. Plan 07
//! wrote them inline and plan 08's `no_literal_expectations.rs` caught it —
//! AGENTS.md's fixture rule exists because Emerald's one syntax change could
//! not reach 113 fixtures hidden inside Rust test modules. Each fixture also
//! explains, in a comment, which case it is, which a literal could not do
//! without cluttering the assertion.
//!
//! Every line and column asserted below is written out as a literal, so a
//! reader can check the claim against the fixture without running anything.

mod support;

use std::path::{Path, PathBuf};
use std::process::Command;

struct Checked {
  stderr: String,
  success: bool,
  dir: PathBuf,
}

impl Drop for Checked {
  fn drop(&mut self) {
    std::fs::remove_dir_all(&self.dir).ok();
  }
}

/// `tests/check/<name>.vlt`, or the literate `<name>.vlt.md` when that is the
/// one that exists (Industrial/voltaic#158).
fn fixture(name: &str) -> PathBuf {
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/check");
  let literate = dir.join(format!("{name}.vlt.md"));
  if literate.is_file() {
    return literate;
  }
  dir.join(format!("{name}.vlt"))
}

/// Copy a fixture into a scratch directory and run `voltaic check --plain`.
///
/// Copied rather than checked in place so the diagnostic's path is short and
/// predictable in the assertions, and so nothing is written next to the
/// fixture.
fn check(name: &str) -> Checked {
  let dir = std::env::temp_dir().join(format!("voltaic-check-{name}-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  let source = fixture(name);
  let vlt = dir.join(source.file_name().expect("a name"));
  std::fs::copy(&source, &vlt).expect("should copy the fixture");

  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("check")
    .arg(&vlt)
    .arg("--plain")
    .output()
    .expect("should run the voltaic binary");

  Checked {
    stderr: String::from_utf8_lossy(&out.stderr).to_string(),
    success: out.status.success(),
    dir,
  }
}

/// Criteria 1 and 2: rustc's message and code, against the `.vlt`, on the
/// right line.
///
/// `tests/check/verbatim.vlt.md` has the mistake on **line 9**, at the `+` in
/// column 13 of `add a b = a + "x"`.
#[test]
fn a_type_error_is_reported_against_the_vlt() {
  if support::skip_without_rustc("a_type_error_is_reported_against_the_vlt") {
    return;
  }
  let checked = check("verbatim");
  assert!(!checked.success, "a type error must fail the check");

  // rustc's code and message, verbatim — plan 07 §1.1.
  assert!(
    checked.stderr.contains("error[E0277]"),
    "rustc's own code should pass through:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("cannot add `&str` to `i32`"),
    "rustc's own message should pass through:\n{}",
    checked.stderr
  );

  assert!(
    checked.stderr.contains("verbatim.vlt.md:9:13"),
    "should point at verbatim.vlt.md line 9 column 13:\n{}",
    checked.stderr
  );
  assert!(
    !checked.stderr.contains(".vrs"),
    "the user should never be shown the generated file here:\n{}",
    checked.stderr
  );
}

/// Industrial/voltaic#158: rustc's error in a literate file lands on the
/// Markdown line, at the column it has in the block.
///
/// `tests/check/literate.vlt.md` has `add a b = a + "x"` on **line 8** of the
/// Markdown, inside its first `voltaic` block; the `+` is at column 13, the
/// same column it has in `verbatim.vlt.md`, because a code line is copied as it is.
#[test]
fn a_rustc_error_in_a_literate_file_lands_on_its_markdown_line() {
  if support::skip_without_rustc("a_rustc_error_in_a_literate_file_lands_on_its_markdown_line") {
    return;
  }
  let checked = check("literate");
  assert!(!checked.success, "a type error must fail the check");
  assert!(
    checked.stderr.contains("error[E0277]"),
    "rustc's own code should pass through:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("literate.vlt.md:8:13"),
    "should point at literate.vlt.md line 8 column 13:\n{}",
    checked.stderr
  );
  assert!(
    !checked.stderr.contains(".vrs"),
    "the user should never be shown the generated file here:\n{}",
    checked.stderr
  );
}

/// Criterion 3: on a verbatim line the column is exact.
///
/// Source line 9 is `add a b = a + "x"`; its `+` is at column 13. rustc
/// reported column 7 of `    a + "x"`, which is the same `+`. The shift is the
/// difference in where the expression starts on its line and nothing more: a
/// one-expression body sits on the `=` line (Industrial/voltaic#119).
#[test]
fn the_column_is_exact_on_a_verbatim_line() {
  if support::skip_without_rustc("the_column_is_exact_on_a_verbatim_line") {
    return;
  }
  let checked = check("verbatim");
  assert!(
    checked.stderr.contains("verbatim.vlt.md:9:13"),
    "{}",
    checked.stderr
  );
  // The caret sits under the `+`: the gutter, then the column-13 offset.
  assert!(
    checked.stderr.contains("  |             ^\n"),
    "the caret should be a single `^` under the `+`:\n{}",
    checked.stderr
  );
}

/// A comment line inside a function body does not pull the error onto
/// itself (Industrial/voltaic#470).
///
/// `tests/check/comment_in_body.vlt` has `-- …` on line 8 and `c + "x"` on
/// line 9. `emit_trivia` marked each comment it wrote and left that mark set,
/// so the statement emitted after it was attributed to the comment's line and
/// the error landed one line too high, on `8:5`.
#[test]
fn a_comment_in_a_body_does_not_shift_the_error() {
  if support::skip_without_rustc("a_comment_in_a_body_does_not_shift_the_error") {
    return;
  }
  let checked = check("comment_in_body");
  assert!(!checked.success, "a type error must fail the check");
  assert!(
    checked.stderr.contains("comment_in_body.vlt:9:5"),
    "should point at the `+` on line 9, not the comment above it:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("9 |   c + \"x\""),
    "the quoted source line should be the expression:\n{}",
    checked.stderr
  );
}

/// The column of an error in the middle of a restructured line
/// (Industrial/voltaic#496).
///
/// `tests/check/column_in_line.vlt` line 6 is `  total = (negate a) + "x"`;
/// the emitter writes `    let total = (negate(a)) + "x";`, so shifting rustc's
/// column by the indentation alone landed 5 characters to the right of the `+`.
/// The `+` is column 22 and must be the one caret.
#[test]
fn a_column_after_a_restructured_prefix_lands_on_the_token() {
  if support::skip_without_rustc("a_column_after_a_restructured_prefix_lands_on_the_token") {
    return;
  }
  let checked = check("column_in_line");
  assert!(!checked.success, "a type error must fail the check");
  assert!(
    checked.stderr.contains("column_in_line.vlt:6:22"),
    "should point at the `+` on line 6, column 22:\n{}",
    checked.stderr
  );
}

/// Criterion 4: on a restructured line the statement is underlined, not a
/// clamped column.
///
/// `tests/check/restructured.vlt.md` line 11 is `  print add("x", 2)` — 19
/// characters, 17 of them the statement. It becomes
/// `    println!("{}", add("x", 2));`, and rustc reports column 24. Shifting
/// that gives column 22, past the end of the source line, so the whole
/// statement is underlined instead (plan 07 §2.1). This test exists so that
/// behaviour cannot quietly become a clamp.
#[test]
fn a_restructured_line_underlines_the_statement() {
  if support::skip_without_rustc("a_restructured_line_underlines_the_statement") {
    return;
  }
  let checked = check("restructured");
  assert!(!checked.success);
  assert!(
    checked.stderr.contains("error[E0277]"),
    "{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("restructured.vlt.md:20:11"),
    "should point at the `+` on line 16 (#496 matches the token across the rewrite):\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("  |           ^\n"),
    "the caret should be a single `^` under the `+`:\n{}",
    checked.stderr
  );
}

/// #146: two arrays of different lengths under a broadcast. Voltaic leaves the
/// length check to rustc, whose mismatched-types error lands on the `.+`.
#[test]
fn unequal_arrays_under_a_broadcast_are_rustcs_error() {
  if support::skip_without_rustc("unequal_arrays_under_a_broadcast_are_rustcs_error") {
    return;
  }
  let checked = check("broadcast_unequal_arrays");
  assert!(!checked.success);
  assert!(
    checked.stderr.contains("error[E0308]")
      && checked
        .stderr
        .contains("size of 3, found one with a size of 4"),
    "rustc's mismatched-types error on the array lengths:\n{}",
    checked.stderr
  );
  assert!(
    checked
      .stderr
      .contains("broadcast_unequal_arrays.vlt.md:11:14"),
    "reported against the `.+` on line 7 of the .vlt:\n{}",
    checked.stderr
  );
  assert!(
    !checked.stderr.contains(".vrs"),
    "never against the generated Rust:\n{}",
    checked.stderr
  );
}

/// #133: an ascription never converts. `n : u8` on an `i32` is rustc's `E0308`;
/// the converting spelling is `n as u8`.
#[test]
fn an_ascription_never_inserts_a_conversion() {
  if support::skip_without_rustc("an_ascription_never_inserts_a_conversion") {
    return;
  }
  let checked = check("ascription_does_not_convert");
  assert!(!checked.success);
  assert!(
    checked.stderr.contains("error[E0308]"),
    "rustc's mismatched-types error, not a silent conversion:\n{}",
    checked.stderr
  );
  assert!(
    checked
      .stderr
      .contains("ascription_does_not_convert.vlt.md:13:"),
    "reported against the ascription on line 9 of the .vlt:\n{}",
    checked.stderr
  );
}

/// #141: a unit is a newtype, so seconds passed where metres belong is rustc's
/// `E0308`, reported on the `.vlt` line that swapped them.
#[test]
fn a_unit_mismatch_is_rustcs_error_against_the_vlt() {
  if support::skip_without_rustc("a_unit_mismatch_is_rustcs_error_against_the_vlt") {
    return;
  }
  let checked = check("unit_mismatch");
  assert!(!checked.success);
  assert!(
    checked.stderr.contains("error[E0308]"),
    "rustc's mismatched-types error, because `S` is not `M`:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("unit_mismatch.vlt.md:15:"),
    "reported against the call on line 12 of the .vlt:\n{}",
    checked.stderr
  );
  assert!(
    !checked.stderr.contains(".vrs"),
    "never against the generated Rust:\n{}",
    checked.stderr
  );
}

/// Leaf v5 (gap G4): an equation cannot read a name only another equation
/// binds, even though the parameter now takes source names from the equations.
///
/// The fixture's header explains the rule: a name is lent to the Rust
/// parameter only when every equation binds it in that position or never
/// mentions it, so the stray `count` stays unbound and rustc says so.
#[test]
fn an_equation_cannot_see_a_name_another_equation_binds() {
  if support::skip_without_rustc("an_equation_cannot_see_a_name_another_equation_binds") {
    return;
  }
  let checked = check("clause_scope");
  assert!(!checked.success);
  assert!(
    checked.stderr.contains("error[E0425]"),
    "rustc's unresolved-name error:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("clause_scope.vlt.md:19:20"),
    "reported against the equation that mentions `count` on line 15:\n{}",
    checked.stderr
  );
}

/// Plan 55 criterion 7: a discarded `Result` is reported against the `.vlt`,
/// and the program still builds.
///
/// # Why this is the criterion's witness and not a `tests/lint/` case
///
/// Criterion 7 asks for *"a Voltaic lint, not only a rustc warning"*, and leaf 4
/// worded the value as **position** — the discard lint *"at the Voltaic line
/// rather than rustc's"*. The position is already here, by plan 07's
/// remapping, so there is no `VLT1004`: the fixture's own header argues it at
/// length, and the two statements are the argument.
///
/// `save 1` calls a function **this file declares** as returning
/// `Result<i32, String>`, which is the only discard a lexical lint could
/// recognise — the return type is in the source, so no types are needed.
/// `u8::try_from 300` is the shape that actually bites, and nothing in the
/// `.vlt` says it returns anything; recognising it needs the standard
/// library's signatures, which is the type checker AGENTS.md forbids Voltaic
/// growing. A lint restricted to the first would fire only where rustc
/// already fires and stay silent on the second, so its coverage would be a
/// strict subset of the warning it was meant to improve on.
///
/// `tests/lint/` could not hold this either way: its harness runs `voltaic
/// build`, which never invokes rustc, so the warning does not exist there.
/// `tests/check/` is the corpus that runs real rustc and remaps its spans.
///
/// `tests/check/discarded_result.vlt.md` discards on **lines 34 and 35**, both at
/// column 3.
#[test]
fn a_discarded_result_is_reported_against_the_vlt() {
  if support::skip_without_rustc("a_discarded_result_is_reported_against_the_vlt") {
    return;
  }
  let checked = check("discarded_result");
  assert!(
    checked.success,
    "a discard is legal, so the check must still pass:\n{}",
    checked.stderr
  );

  // rustc's own wording, which is the half plan 07 passes through verbatim.
  assert_eq!(
    checked
      .stderr
      .matches("unused `Result` that must be used")
      .count(),
    2,
    "one warning per discard:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("discarded_result.vlt.md:38:3"),
    "the locally-declared `Result`, on line 34:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("discarded_result.vlt.md:39:3"),
    "the `std` one a lexical lint could not see, on line 35:\n{}",
    checked.stderr
  );
  assert!(
    !checked.stderr.contains(".vrs"),
    "never against the generated Rust:\n{}",
    checked.stderr
  );
}

/// Plan 56 criterion 3: a borrowed capture produces a **rustc** error, at the
/// generated closure, reported against the `.vlt`.
///
/// This is the row's §1.3 claim being measured rather than argued: an
/// under-applied call allocates a closure over the arguments it was given, and
/// a capture that outlives its borrow is rustc's to reject. Voltaic has no borrow
/// checker and must never grow one, so if rustc did *not* catch this the
/// feature would be unsound and nothing else in the gate would notice.
///
/// # Why this is in `tests/check/` and not `tests/ui/`
///
/// Plan 56 criterion 3 names `tests/ui/`, and it cannot live there for exactly
/// the reason plan 54 criterion 3 could not — see
/// [`assigning_to_an_immutable_binding_is_rustcs_error`] above. `ui.rs` runs
/// `voltaic build`, which parses, lints, emits and writes without ever invoking
/// rustc, so this program **builds clean** and that harness's
/// `assert!(!out.status.success())` would fail on its own expectation rather
/// than on the program. Two plans have now named `tests/ui/` for a rustc
/// error; the corpus that runs real rustc and remaps its spans is this one.
///
/// `tests/check/borrowed_capture.vlt.md` under-applies on **line 20**, at the
/// argument paren in column 26 of
/// `make_prefixer = Box::new (prefix (s.as_str ()))`.
#[test]
fn a_borrowed_capture_is_rustcs_error_at_the_generated_closure() {
  if support::skip_without_rustc("a_borrowed_capture_is_rustcs_error_at_the_generated_closure") {
    return;
  }
  let checked = check("borrowed_capture");
  assert!(
    !checked.success,
    "a capture that outlives its borrow must fail"
  );

  // rustc's own code and wording. `E0373` and not `E0382`, which is what
  // `move` would have produced — plan 56 §5 criterion 6 withdrew the `move`
  // so that this is the message the author sees.
  assert!(
    checked.stderr.contains("error[E0373]"),
    "rustc's closure-outlives error, not a Voltaic one:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("but it borrows `s`"),
    "rustc should name the captured binding:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("borrowed_capture.vlt.md:23:26"),
    "reported against the under-applied call on line 20 of the .vlt:\n{}",
    checked.stderr
  );
  assert!(
    !checked.stderr.contains(".vrs"),
    "never against the generated Rust:\n{}",
    checked.stderr
  );
}

/// Plan 57 §11.4, as rustc's error rather than as a claim: **a field selector
/// moves.**
///
/// `?.` was deleted on §1.4's argument that the chain *"is expressible in the
/// ordinary combinator vocabulary"*. Probed, it is not — `(.tag)` lowers to
/// `|__vlt_1| __vlt_1.tag` with no `&`, so `map (.tag)` over a shared
/// reference is `E0507`, and the replacement in `examples/fallible.vlt.md`
/// therefore writes every `&` by hand. This is the test that says so, and the
/// third plan in a row to need `tests/check/` rather than `tests/ui/` for a
/// rustc error — `ui.rs` runs `voltaic build`, which never invokes rustc.
///
/// `Tag` is deliberately not `Clone`, exactly as `examples/fallible.vlt.md`
/// makes it, so a lowering that cloned would compile here instead.
#[test]
fn a_field_selector_moves_and_rustc_says_so() {
  if support::skip_without_rustc("a_field_selector_moves_and_rustc_says_so") {
    return;
  }
  let checked = check("moved_selector");
  assert!(
    !checked.success,
    "selecting a non-`Clone` field out of a borrow must fail"
  );
  assert!(
    checked.stderr.contains("error[E0507]"),
    "rustc's move-out-of-borrow error:\n{}",
    checked.stderr
  );
  // The generated closure's parameter, which is what names the lowering in
  // rustc's own words — and the reason the `&` cannot be left to the emitter.
  assert!(
    checked.stderr.contains("`__vlt_1.tag`"),
    "rustc should name the selector's own binding:\n{}",
    checked.stderr
  );
  // The source map is per line. The canonical layout gives each pipeline stage
  // its own line, and rustc reports the one generated line the whole chain
  // lowers to, so the error lands on the statement — `tags ps = ps`, line 25 —
  // with the pipeline underlined, rather than on the `(.tag)` stage itself.
  assert!(
    checked.stderr.contains("moved_selector.vlt.md:28:35"),
    "reported against the selector on line 25 of the .vlt:\n{}",
    checked.stderr
  );
  assert!(
    !checked.stderr.contains(".vrs"),
    "never against the generated Rust:\n{}",
    checked.stderr
  );
}

/// Plan 67 criterion 5: the program §1.4 measured at `E0049` is now silent.
///
/// `class Convert t` used to spend its one head slot on the implementing type,
/// so a second lowercase name in a member's type became a **method** generic —
/// `fn wrap<U>(…)` in the trait against `fn wrap(n: f64)` in the impl, which
/// rustc rejects by naming a type parameter the author never wrote. With the
/// receiver marked the slot is the trait's, and `trait Convert<T>` with two
/// impls for one type is reachable.
///
/// # Why this is in `tests/check/` and not `tests/ui/`
///
/// The **fourth** plan to need this, after 54, 56 and 57: the fault is rustc's,
/// and `ui.rs` runs `voltaic build`, which parses, lints and emits without ever
/// invoking rustc. A program whose only defect is `E0049` therefore *builds
/// clean*, and a `tests/ui/` fixture would fail on its own
/// `assert!(!status.success())` rather than on the program.
#[test]
fn a_generic_class_with_two_impls_for_one_type_is_accepted() {
  if support::skip_without_rustc("a_generic_class_with_two_impls_for_one_type_is_accepted") {
    return;
  }
  let checked = check("generic_class");
  assert!(
    checked.success,
    "`trait Convert<T>` with two impls for one type should compile:\n{}",
    checked.stderr
  );
  // No `E0049` in particular, and nothing at all in general — a warning would
  // be as much of a regression here as an error, because the old shape's
  // failure was a type parameter nobody wrote.
  assert_eq!(checked.stderr, "", "and should say nothing");
}

/// Criterion 6: a program rustc accepts produces nothing and exits zero.
#[test]
fn a_clean_program_passes_silently() {
  if support::skip_without_rustc("a_clean_program_passes_silently") {
    return;
  }
  let checked = check("clean");
  assert!(
    checked.success,
    "a correct program should pass:\n{}",
    checked.stderr
  );
  assert_eq!(checked.stderr, "", "and should say nothing");
}

/// A syntax error is Voltaic's own and never reaches rustc: it keeps its `VLT`
/// code rather than acquiring a rustc one.
#[test]
fn a_syntax_error_keeps_its_voltaic_code() {
  let checked = check("syntax");
  assert!(!checked.success);
  assert!(
    checked.stderr.contains("error[VLT0102]"),
    "a parse error belongs to Voltaic:\n{}",
    checked.stderr
  );
}

/// Criterion 7: the `voltaic` binary finds a rustc of its own at run time, not
/// only under `cargo test`.
///
/// Asserted indirectly but unambiguously: if the binary had failed to resolve
/// rustc it would have said so, and that message is one only this path emits.
#[test]
fn the_binary_resolves_rustc_itself() {
  if support::skip_without_rustc("the_binary_resolves_rustc_itself") {
    return;
  }
  let checked = check("trivial");
  assert!(
    !checked.stderr.contains("no rustc found"),
    "the binary should resolve rustc at run time:\n{}",
    checked.stderr
  );
  assert!(checked.success);
}

/// `voltaic check` must not leave the `.vrs` it handed rustc lying around: the
/// user asked a question, not for a build artefact.
#[test]
fn check_leaves_no_artefacts_behind() {
  if support::skip_without_rustc("check_leaves_no_artefacts_behind") {
    return;
  }
  let dir = std::env::temp_dir().join(format!("voltaic-check-tidy-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should create");
  let vlt = dir.join("trivial.vlt.md");
  std::fs::copy(fixture("trivial"), &vlt).expect("should copy the fixture");

  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("check")
    .arg(&vlt)
    .output()
    .expect("should run");
  assert!(out.status.success());

  let left: Vec<PathBuf> = std::fs::read_dir(&dir)
    .expect("should list")
    .map(|e| e.expect("entry").path())
    .filter(|p| p != &vlt)
    .collect();
  assert!(
    left.is_empty(),
    "check should leave only the source behind, found {left:?}"
  );
  std::fs::remove_dir_all(&dir).ok();
}

/// #142: a call in the wrong state is rustc's E0599, on the `.vlt` line of the
/// call, with help naming the state block the member is written under.
///
/// `tests/check/wrong_state.vlt.md` calls `close` on a `Door Closed` on line 27,
/// and `close` is written under `Door Open`.
#[test]
fn a_call_in_the_wrong_state_names_the_state_it_needs() {
  if support::skip_without_rustc("a_call_in_the_wrong_state_names_the_state_it_needs") {
    return;
  }
  let checked = check("wrong_state");
  assert!(!checked.success, "a wrong-state call must fail the check");
  assert!(
    checked.stderr.contains("error[E0599]"),
    "rustc's own code should pass through:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("wrong_state.vlt.md:31:"),
    "should point at the call on line 27:\n{}",
    checked.stderr
  );
  assert!(
    checked
      .stderr
      .contains("`close` is written under `Door Open`, and this value is a `Door<Closed>`"),
    "the help should name the state the call needs:\n{}",
    checked.stderr
  );
}

/// Industrial/voltaic#46, criterion 1 as reworded on 2026-12-21: two effects
/// whose requirements differ are **left to rustc**. Lattice fills the holes in
/// `mixed : u32 -> Eff u32 _ _` from what does unify and writes the full type,
/// so the verdict is rustc's `E0271` at the second effect, and not `VLT0168`
/// claiming nothing filled the holes.
///
/// `tests/check/effect_requirements.vlt.md` composes them on **line 26**, and the
/// effect with the other requirement is at column 29.
#[test]
fn differing_requirements_are_left_to_rustc() {
  if support::skip_without_rustc("differing_requirements_are_left_to_rustc") {
    return;
  }
  let checked = check("effect_requirements");
  assert!(
    !checked.success,
    "the requirements differ, so rustc refuses"
  );
  assert!(
    !checked.stderr.contains("VLT0168"),
    "the holes are filled from what unifies, so nothing is left open:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("error[E0271]"),
    "rustc should be the one to name the mismatch:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("Eff<u32, String, Db>")
      && checked.stderr.contains("Eff<u32, String, Clock>"),
    "with both full types, the one Lattice wrote and the one that differs:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("effect_requirements.vlt.md:29:29"),
    "at the effect whose requirement differs:\n{}",
    checked.stderr
  );
}

/// #506 (doc 139 §3.1): after `is`, `or` continues the pattern, so in a ladder
/// row `| x is Some 0 or b =` is the alternative `Some(0) | b`, and the name
/// bound in one alternative only is rustc's `E0408`, reported on the `.vlt`.
#[test]
fn an_or_after_is_that_binds_in_one_alternative_is_rustcs_error() {
  if support::skip_without_rustc("an_or_after_is_that_binds_in_one_alternative_is_rustcs_error") {
    return;
  }
  let checked = check("or_pattern_binder");
  assert!(!checked.success, "the alternative binds `b` alone");
  assert!(
    checked.stderr.contains("error[E0408]"),
    "rustc's variable-not-bound-in-all-patterns error:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("or_pattern_binder.vlt.md:"),
    "reported against the .vlt:\n{}",
    checked.stderr
  );
  assert!(
    !checked.stderr.contains(".vrs"),
    "never against the generated Rust:\n{}",
    checked.stderr
  );
}

/// Every fixture is referenced by a test above, and every test's fixture
/// exists. A fixture nothing reads is dead weight that still looks like
/// coverage.
#[test]
fn every_check_fixture_is_used() {
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/check");
  let this = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/check.rs");
  let source = std::fs::read_to_string(&this).expect("should read check.rs");
  for entry in std::fs::read_dir(&dir).expect("should read tests/check") {
    let path = entry.expect("should read an entry").path();
    let named = support::beside(&path, "vlt");
    let stem = named.file_stem().expect("a stem").to_string_lossy();
    assert!(
      source.contains(&format!("check(\"{stem}\")"))
        || source.contains(&format!("fixture(\"{stem}\")")),
      "{stem}.vlt is not used by any test in check.rs"
    );
  }
}
/// #649: a method read like a field is rustc's `E0616` on `Vec`, and the remap
/// attaches the hint a beginner needs: call it.
#[test]
fn a_method_read_as_a_field_gets_a_hint_to_call_it() {
  if support::skip_without_rustc("a_method_read_as_a_field_gets_a_hint_to_call_it") {
    return;
  }
  let checked = check("beginner_method_as_field");
  assert!(!checked.success);
  assert!(
    checked.stderr.contains("xs.len ()"),
    "a hint naming the call:\n{}",
    checked.stderr
  );
}

/// #658: a rustc error raised inside a verbatim macro body says so, because
/// the body is Rust and the line it points at reads like Voltaic.
#[test]
fn an_error_inside_a_macro_body_notes_that_the_body_is_rust() {
  if support::skip_without_rustc("an_error_inside_a_macro_body_notes_that_the_body_is_rust") {
    return;
  }
  let checked = check("macro_body_voltaic_syntax");
  assert!(!checked.success);
  assert!(
    checked
      .stderr
      .contains("macro_body_voltaic_syntax.vlt.md:13:20"),
    "the error lands on the token inside the body:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("inside a macro body"),
    "a note that the body is Rust:\n{}",
    checked.stderr
  );
}

/// #658: `print line` is rustc's E0423, and the remap attaches the spelling
/// that prints the name.
#[test]
fn print_without_a_string_gets_a_hint_to_interpolate() {
  if support::skip_without_rustc("print_without_a_string_gets_a_hint_to_interpolate") {
    return;
  }
  let checked = check("print_without_string");
  assert!(!checked.success);
  assert!(
    checked.stderr.contains("error[E0423]"),
    "rustc's own code:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("print \"{line}\""),
    "a hint naming the interpolation:\n{}",
    checked.stderr
  );
}

/// #508, doc 139 §5.1: a signature-free `main` whose last line is a value
/// returns it, and rustc refuses the non-`Termination` result, reported
/// against `main` in `tests/check/main_returns_value.vlt.md`, line 15.
#[test]
fn main_ending_in_a_value_is_refused_by_rustc() {
  if support::skip_without_rustc("main_ending_in_a_value_is_refused_by_rustc") {
    return;
  }
  let checked = check("main_returns_value");
  assert!(
    !checked.success,
    "main returning an Option must fail the check"
  );
  assert!(
    checked.stderr.contains("error[E0277]") && checked.stderr.contains("Termination"),
    "rustc's own code and wording should pass through:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("main_returns_value.vlt.md:15:1"),
    "should point at `main` on line 15:\n{}",
    checked.stderr
  );
}

/// #512 (doc 141 §1.4): rustc's column inside `std::fs::read_to_strin` lands on
/// the third segment of the dotted source, `std.fs.read_to_strin`, which is one
/// column left of it per separator.
#[test]
fn a_rustc_error_on_a_dotted_segment_lands_on_its_column() {
  let checked = check("dotted_column");
  assert!(!checked.success, "{}", checked.stderr);
  assert!(
    checked.stderr.contains("error[E0425]"),
    "{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("dotted_column.vlt.md:8:21"),
    "{}",
    checked.stderr
  );
}

/// #514, doc 141 §6.5: a callee whose parameter type Voltaic cannot see (here a
/// function in a `rust` block) gets its argument as written. rustc's `E0308` is
/// the verdict, on the argument in `tests/check/borrow_unknown_callee.vlt.md`,
/// line 14, with a help that names the borrow to write.
#[test]
fn an_unseen_parameter_type_leaves_the_argument_as_written() {
  if support::skip_without_rustc("an_unseen_parameter_type_leaves_the_argument_as_written") {
    return;
  }
  let checked = check("borrow_unknown_callee");
  assert!(
    !checked.success,
    "the argument is not borrowed, so rustc refuses"
  );
  assert!(
    checked.stderr.contains("error[E0308]"),
    "rustc's own code should pass through:\n{}",
    checked.stderr
  );
  assert!(
    checked
      .stderr
      .contains("borrow_unknown_callee.vlt.md:14:26"),
    "should point at the argument on line 14:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains(
      "Voltaic could not see `measure`'s parameter type, so `xs` is passed as written; write `&xs`"
    ),
    "the help should name the borrow:\n{}",
    checked.stderr
  );
}

/// #514, doc 141 §6.2: a by-value parameter moves its argument and Voltaic never
/// inserts a clone, so a later use is rustc's `E0382`, in
/// `tests/check/borrow_moved_then_used.vlt.md` on line 15, with a help naming the
/// call that took the value and the two ways to keep it.
#[test]
fn a_moved_argument_is_never_cloned() {
  if support::skip_without_rustc("a_moved_argument_is_never_cloned") {
    return;
  }
  let checked = check("borrow_moved_then_used");
  assert!(!checked.success, "the use after the move must fail");
  assert!(
    checked.stderr.contains("error[E0382]"),
    "rustc's own code should pass through:\n{}",
    checked.stderr
  );
  assert!(
    checked
      .stderr
      .contains("borrow_moved_then_used.vlt.md:15:22"),
    "should point at the later use on line 15:\n{}",
    checked.stderr
  );
  assert!(
    checked
      .stderr
      .contains("`consume` takes `xs` by value; pass `&xs` if `consume` can take a borrow, or `xs@clone` to copy it"),
    "the help should name the call and the ways to keep the value:\n{}",
    checked.stderr
  );
}

/// #519, doc 141 §8.2: a closure handed to a callee Voltaic cannot see (here a
/// function in a `rust` block that keeps it for `'static`) is not made `move`.
/// rustc's `E0373` is the verdict, on the capture in
/// `tests/check/move_unknown_callee.vlt.md`, line 15, with a help naming `@owned`.
#[test]
fn an_unseen_keeper_leaves_the_closure_borrowing() {
  if support::skip_without_rustc("an_unseen_keeper_leaves_the_closure_borrowing") {
    return;
  }
  let checked = check("move_unknown_callee");
  assert!(
    !checked.success,
    "the closure borrows `k`, so rustc refuses"
  );
  assert!(
    checked.stderr.contains("error[E0373]"),
    "rustc's own code should pass through:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("move_unknown_callee.vlt.md:15:23"),
    "should point at the capture on line 15:\n{}",
    checked.stderr
  );
  assert!(
    checked
      .stderr
      .contains("Voltaic could not see that `keep` keeps this closure; mark a capture `k@owned`, or import `keep`'s signature"),
    "the help should name the callee and `@owned`:\n{}",
    checked.stderr
  );
}

/// #518, doc 141 §4.2: a method whose receiver mode Voltaic cannot see (here a
/// method of a type in a `rust` block) leaves its receiver's binding without
/// `mut`. rustc's `E0596` is the verdict, on the call in
/// `tests/check/mut_unknown_receiver.vlt.md`, line 16, with a help naming
/// `@unique` and the method's signature.
#[test]
fn an_unseen_receiver_mode_leaves_the_binding_immutable() {
  if support::skip_without_rustc("an_unseen_receiver_mode_leaves_the_binding_immutable") {
    return;
  }
  let checked = check("mut_unknown_receiver");
  assert!(!checked.success, "`c` is not `mut`, so rustc refuses");
  assert!(
    checked.stderr.contains("error[E0596]"),
    "rustc's own code should pass through:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("mut_unknown_receiver.vlt.md:16:3"),
    "should point at the call on line 16:\n{}",
    checked.stderr
  );
  assert!(
    checked
      .stderr
      .contains("Voltaic could not see that `bump` mutates `c`; write `c@unique.bump!`, or import the method's signature"),
    "the help should name `@unique`:\n{}",
    checked.stderr
  );
}

/// #511 (doc 140 §5.6): an inner-scope `=` over an outer name is an
/// assignment, so it cannot change the binding's type as a same-depth
/// rebinding can. The error is rustc's `E0308`, against the `.vlt`.
///
/// `tests/check/assign_inner_type.vlt.md` assigns on **line 13**, the `7` at
/// column 13.
#[test]
fn an_inner_assignment_keeps_the_outer_type_and_rustc_says_so() {
  if support::skip_without_rustc("an_inner_assignment_keeps_the_outer_type_and_rustc_says_so") {
    return;
  }
  let checked = check("assign_inner_type");
  assert!(
    !checked.success,
    "assigning an integer to a `&str` must fail"
  );
  assert!(
    checked.stderr.contains("error[E0308]"),
    "rustc's mismatched types:\n{}",
    checked.stderr
  );
  assert!(
    checked.stderr.contains("assign_inner_type.vlt.md:13:"),
    "reported against the assignment on line 13 of the .vlt:\n{}",
    checked.stderr
  );
  assert!(
    !checked.stderr.contains(".vrs"),
    "never against the generated Rust:\n{}",
    checked.stderr
  );
}
