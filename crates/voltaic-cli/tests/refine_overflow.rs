//! The refinement stage proves over Rust's integers, not the mathematical ones
//! (Industrial/voltaic#612, doc 134 §3.2 and §7).
//!
//! Until #612 this file asserted the opposite: that three programs whose
//! proofs hold only over unbounded integers were **accepted**, as a known gap.
//! `add.vlt.md` passes `i` under `i + 1 < xs.len`, which wraps at `usize::MAX`;
//! `sub.vlt.md` passes `i - 1` under `i < xs.len`, which wraps at zero;
//! `signed.vlt.md` passes `n + 1` under `n > 0`, which wraps at `i32::MAX`. Each
//! is now refused with `VLT0803`, and the message says the proof would need
//! the arithmetic not to overflow.
//!
//! The `_guarded` twins are the same calls under an ordinary guard that rules
//! the overflow out, and they are proved: a sound encoding still has to prove
//! what is true. `proved_own.vlt.md` and `checked_own.vlt.md` are one function
//! twice. A refinement every caller proved is a fact inside the function; one
//! `@checked` may have only asserted at run time is a fact only where its own
//! arithmetic did not wrap. `untyped.vlt.md` is doc 134 §3.2 rule 2: arithmetic
//! on a name with no written integer type has no range, so it is never
//! assumed to fit.
//!
//! A refinement is erased, so nothing in the generated Rust depends on these
//! proofs. Needs Z3, as `crates/voltaic-lattice/tests/solver.rs` does: an
//! unanswered refinement is an error, so a missing solver fails the accepted
//! cases, and the refused ones are held to `VLT0803`, which a missing solver
//! never reports.

use std::path::{Path, PathBuf};
use std::process::Command;

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/refine_overflow")
    .join(name)
}

/// Whether the build succeeded, and its stderr with the report's line breaks
/// and gutter removed, so a phrase can be looked for across a wrapped line.
fn build(name: &str) -> (bool, String) {
  let dir = std::env::temp_dir().join(format!(
    "voltaic-refine-overflow-{}-{name}",
    std::process::id()
  ));
  let _ = std::fs::remove_dir_all(&dir);
  std::fs::create_dir_all(&dir).expect("should make a scratch directory");
  let copy = dir.join(name);
  std::fs::copy(fixture(name), &copy).expect("should copy the fixture");
  let run = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(&copy)
    .env("VOLTAIC_REFINE_CACHE", dir.join("cache"))
    .output()
    .expect("should run voltaic build");
  let stderr = String::from_utf8_lossy(&run.stderr).replace('│', " ");
  let flat = stderr.split_whitespace().collect::<Vec<_>>().join(" ");
  let _ = std::fs::remove_dir_all(&dir);
  (run.status.success(), flat)
}

#[test]
fn a_proof_that_needs_arithmetic_not_to_overflow_is_refused() {
  for (name, operation) in [
    ("add.vlt.md", "`i + 1` in `usize`"),
    ("sub.vlt.md", "`i + -1` in `usize`"),
    ("signed.vlt.md", "`n + 1` in `i32`"),
  ] {
    let (accepted, stderr) = build(name);
    assert!(
      !accepted && stderr.contains("VLT0803"),
      "{name} should be refused as unproved:\n{stderr}"
    );
    assert!(
      stderr.contains("could not overflow") && stderr.contains(operation),
      "{name} should name {operation} as the arithmetic that may overflow:\n{stderr}"
    );
  }
}

#[test]
fn the_same_calls_under_a_guard_that_rules_overflow_out_are_proved() {
  for name in [
    "add_guarded.vlt.md",
    "sub_guarded.vlt.md",
    "signed_guarded.vlt.md",
    "proved_own.vlt.md",
  ] {
    let (accepted, stderr) = build(name);
    assert!(
      accepted && !stderr.contains("VLT08"),
      "{name} should be proved:\n{stderr}"
    );
  }
}

#[test]
fn a_bit_proof_that_holds_only_at_64_bits_is_refused_for_usize() {
  let (accepted, stderr) = build("pointer_width.vlt.md");
  assert!(
    !accepted && stderr.contains("VLT0803"),
    "pointer_width.vlt.md should be refused, as it fails at 16 bits:\n{stderr}"
  );
}

#[test]
fn a_len_field_on_a_user_type_is_not_a_collection_length() {
  let (accepted, stderr) = build("user_len.vlt.md");
  assert!(
    !accepted && stderr.contains("VLT0803"),
    "user_len.vlt.md should be refused, as `b.len` is an `i32`:\n{stderr}"
  );
}

#[test]
fn a_checked_refinement_is_a_fact_only_where_its_arithmetic_did_not_wrap() {
  let (accepted, stderr) = build("checked_own.vlt.md");
  assert!(
    !accepted && stderr.contains("VLT0803") && stderr.contains("`i + 1` in `usize`"),
    "checked_own.vlt.md should be refused inside `after`:\n{stderr}"
  );
}

#[test]
fn arithmetic_on_a_name_with_no_written_type_is_never_assumed_to_fit() {
  let (accepted, stderr) = build("untyped.vlt.md");
  assert!(
    !accepted && stderr.contains("VLT0803") && stderr.contains("integer type is not written"),
    "untyped.vlt.md should be refused for want of a type:\n{stderr}"
  );
}
