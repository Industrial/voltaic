//! Inferred error unions (#140, `docs/105 - 107 - Inferred Error Unions.md`).
//!
//! `examples/error_union.vlt.md` writes no error type for `load` or `total`, and
//! its generated Rust must be exactly what a programmer writes by hand for the
//! same program: `tests/error_union/twin.rs`. Comments and whitespace are not
//! compared, so the twin can be formatted by the repository's own rustfmt.
//! That the example compiles and prints its `.stdout` is `examples.rs`'s and
//! `run.rs`'s job.

mod support;

use std::path::Path;

fn code(text: &str) -> String {
  text
    .lines()
    .filter(|l| !l.trim_start().starts_with("//"))
    .flat_map(str::split_whitespace)
    .collect()
}

#[test]
fn an_inferred_union_is_the_hand_written_wrapper_enum() {
  let here = Path::new(env!("CARGO_MANIFEST_DIR"));
  let generated = support::transpile_path(&here.join("../../examples/error_union.vlt.md"))
    .rust
    .clone();
  let twin = std::fs::read_to_string(here.join("tests/error_union/twin.rs"))
    .expect("the twin should be readable");
  assert_eq!(code(&generated), code(&twin));
}

#[test]
fn the_union_names_nothing_outside_std() {
  let here = Path::new(env!("CARGO_MANIFEST_DIR"));
  let generated = support::transpile_path(&here.join("../../examples/error_union.vlt.md"))
    .rust
    .clone();
  for line in generated.lines().filter(|l| l.contains("::")) {
    let roots = line
      .split(|c: char| !(c.is_alphanumeric() || c == '_' || c == ':'))
      .filter(|w| w.contains("::"))
      .filter_map(|w| w.split("::").next());
    for root in roots {
      assert!(
        matches!(
          root,
          "std" | "LoadError" | "TotalError" | "ParseError" | "RangeError"
        ),
        "`{root}` in `{line}` is outside `std` and the program"
      );
    }
  }
}
