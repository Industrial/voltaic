//! `voltaic sig --deny` — the row bound (Industrial/voltaic#131).
//!
//! A crate can require that no definition in it carries an effect: a
//! configuration crate says "nothing here has `io`", and CI fails when the
//! inferred row exceeds that. The owner chose the CLI gate over a declared row
//! in a written signature (2026-12-07), so this needs no surface change.
//!
//! The report names the file, the line, the definition and its row. It does not
//! name the call that introduced the effect, because the row walker carries no
//! provenance. The blind spots are doc 93 §10.9's, restated in §10.12. The one
//! exception is `diverge` (#153): `--deny diverge` is the totality bound, and
//! under it each refusal names the recursive call that is not structural, or the
//! loop, from `voltaic_lattice::witnesses` (doc 106 §4).
//!
//! The impure fixture holds the positive control: `greeting` performs no IO of
//! its own and has `io` only through `hostname`. A gate that read a body's own
//! effects and skipped its callees' would pass `greeting` and fail here.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn fixtures() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/deny")
}

fn deny(effects: &str, inputs: &[PathBuf]) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(["sig", "--deny", effects])
    .args(inputs)
    .output()
    .expect("should run voltaic sig")
}

#[test]
fn an_io_definition_fails_the_gate_naming_file_definition_and_row() {
  let impure = fixtures().join("impure.vlt.md");
  let run = deny("io", std::slice::from_ref(&impure));
  let stderr = String::from_utf8_lossy(&run.stderr);
  assert!(
    !run.status.success(),
    "an io definition should fail:\n{stderr}"
  );
  let shown = impure.display().to_string();
  assert!(
    stderr.contains(&format!(
      "{shown}:6:1: `hostname` has io, which `--deny` refuses"
    )),
    "the refusal names the file, the line and the definition:\n{stderr}"
  );
  assert!(
    stderr.contains("  row  hostname ! io\n"),
    "the refusal prints the row:\n{stderr}"
  );
  assert!(
    stderr.contains("`greeting` has io"),
    "a caller of an io definition carries io too:\n{stderr}"
  );
  assert!(
    !stderr.contains("`twice`"),
    "a pure definition is not named:\n{stderr}"
  );
  assert!(
    stderr.contains("2 definition(s) carry an effect `--deny io` refuses"),
    "exactly two definitions offend:\n{stderr}"
  );
}

#[test]
fn a_pure_fixture_passes() {
  let run = deny("io", &[fixtures().join("pure.vlt.md")]);
  assert!(
    run.status.success(),
    "a pure file should pass:\n{}",
    String::from_utf8_lossy(&run.stderr)
  );
  assert!(String::from_utf8_lossy(&run.stdout).contains("no definition carries io"));
}

#[test]
fn an_effect_not_denied_does_not_fail_the_gate() {
  let run = deny("panic,async", &[fixtures().join("impure.vlt.md")]);
  assert!(
    run.status.success(),
    "io is present but only panic and async are denied:\n{}",
    String::from_utf8_lossy(&run.stderr)
  );
}

#[test]
fn a_directory_is_walked_for_every_vlt_below_it() {
  let run = deny("io", &[fixtures()]);
  let stderr = String::from_utf8_lossy(&run.stderr);
  assert!(
    !run.status.success(),
    "the directory holds impure.vlt.md:\n{stderr}"
  );
  assert!(stderr.contains("impure.vlt.md:6:1: `hostname`"), "{stderr}");
  assert!(
    !stderr.contains("/pure.vlt.md:"),
    "a pure file below it is not named:\n{stderr}"
  );
}

/// #153: `--deny diverge` is the totality bound. Structural recursion and a
/// cursor over a collection pass it.
#[test]
fn structural_recursion_passes_the_totality_bound() {
  let run = deny("diverge", &[fixtures().join("total.vlt.md")]);
  assert!(
    run.status.success(),
    "a structurally recursive function is total:\n{}",
    String::from_utf8_lossy(&run.stderr)
  );
  assert!(String::from_utf8_lossy(&run.stdout).contains("no definition carries diverge"));
}

/// #153: a recursive call that is not structural is refused under the bound,
/// and the refusal names that call and its line. A `loop` is named too, and a
/// caller of a diverging definition is refused with it.
#[test]
fn recursion_that_is_not_structural_is_refused_naming_the_call() {
  let partial = fixtures().join("partial.vlt.md");
  let run = deny("diverge", std::slice::from_ref(&partial));
  let stderr = String::from_utf8_lossy(&run.stderr);
  assert!(!run.status.success(), "partial.vlt.md diverges:\n{stderr}");
  let shown = partial.display().to_string();
  assert!(
    stderr.contains(&format!(
      "{shown}:6:1: `countdown` has diverge, which `--deny` refuses"
    )),
    "{stderr}"
  );
  assert!(
    stderr.contains(
      "  9:14: the recursive call `countdown $ n - 1` passes no argument that is a part of the parameter in its place, so it is not structural recursion"
    ),
    "the refusal names the call that is not structural:\n{stderr}"
  );
  assert!(
    stderr.contains("  14:3: `loop` starts a loop"),
    "a loop is named:\n{stderr}"
  );
  assert!(stderr.contains("`caller` has diverge"), "{stderr}");
  assert!(
    stderr.contains("3 definition(s) carry an effect `--deny diverge` refuses"),
    "{stderr}"
  );
}

/// #737: a method call is not a call of a same-named free function or of
/// another type's member. `Cursor.starts_with` calls `str::starts_with` and
/// `arity` calls `Option::map`; before #737 both were refused as `diverge`.
#[test]
fn a_method_call_is_not_taken_for_a_same_named_local_definition() {
  let input = fixtures().join("method_not_local.vlt.md");
  let run = deny("diverge", std::slice::from_ref(&input));
  let stderr = String::from_utf8_lossy(&run.stderr);
  assert!(
    stderr.contains("`map` has diverge"),
    "the recursive `map` is refused:\n{stderr}"
  );
  for name in ["starts_with", "arity"] {
    assert!(
      !stderr.contains(&format!("`{name}` has")),
      "`{name}` makes a method call, not a recursive one:\n{stderr}"
    );
  }
}
