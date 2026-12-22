//! Industrial/voltaic#302 (a): the migrate gate compares generated Rust after
//! normalising spelling, and `strict = true` (`--strict`) keeps byte identity.

use voltaic_driver::{Gate, compare_with, normalised};

fn passes(strict: bool, before: &str, after: &str) -> bool {
  matches!(compare_with(strict, before, after), Gate::Identical)
}

#[test]
fn imports_sorted_and_merged_are_the_same_imports() {
  let before = "use a::X;\nuse a::y;\nfn f() {}\n";
  let after = "use a::{X, y};\nfn f() {}\n";
  assert!(passes(false, before, after));
  assert!(!passes(true, before, after), "strict keeps byte identity");
}

#[test]
fn nested_import_trees_are_flattened() {
  let before = "use a::b::X;\nuse a::c::Y;\nuse a::c::Z;\n";
  let after = "use a::{b::X, c::{Z, Y}};\n";
  assert!(passes(false, before, after));
}

#[test]
fn a_different_import_is_still_different() {
  assert!(!passes(false, "use a::X;\n", "use a::{X, y};\n"));
}

#[test]
fn braces_commas_and_whitespace_around_an_arm_do_not_matter() {
  let before = "match v {\n  None => { x }\n  Some(n) => n,\n}\n";
  let after = "match v {\n  None => x,\n  Some(n) => n,\n}\n";
  assert!(passes(false, before, after));
  assert!(!passes(true, before, after));
}

#[test]
fn parentheses_around_no_operator_are_redundant() {
  assert!(passes(false, "let y = (x);\n", "let y = x;\n"));
  assert!(passes(false, "f((a))\n", "f(a)\n"));
}

#[test]
fn parentheses_that_group_an_operator_are_kept() {
  assert!(!passes(
    false,
    "let y = (a + b) * c;\n",
    "let y = a + b * c;\n"
  ));
}

#[test]
fn changed_meaning_is_not_normalised_away() {
  assert!(!passes(false, "let y = a + b;\n", "let y = a - b;\n"));
  assert!(!passes(false, "x.push(a);\n", "x.push(b);\n"));
}

#[test]
fn imports_lead_the_normal_form() {
  let once = normalised("use a::{B, c};\nfn f(x: u8) -> u8 { (x) }\n");
  assert!(once.starts_with("a::B\na::c\n"));
}

/// A closure's `move` is forgiven (Industrial/voltaic#640): rustc checks the capture
/// either way, so a wrong mode fails to compile instead of running differently. A
/// name that only ends in `move` is not the keyword, and `--strict` forgives nothing.
#[test]
fn a_closures_move_is_a_spelling() {
  let with =
    "fn f(xs: Vec<u8>) {\n    xs.into_iter().flat_map(move |x| {\n        g(x)\n    });\n}\n";
  let without =
    "fn f(xs: Vec<u8>) {\n    xs.into_iter().flat_map(|x| {\n        g(x)\n    });\n}\n";
  assert!(passes(false, with, without));
  assert!(passes(false, "let f = move || a;\n", "let f = || a;\n"));
  assert!(!passes(true, with, without));
  assert!(!passes(false, "let n = remove | b;\n", "let n = re | b;\n"));
  assert!(!passes(false, "say(\"move |x|\");\n", "say(\"|x|\");\n"));
}
