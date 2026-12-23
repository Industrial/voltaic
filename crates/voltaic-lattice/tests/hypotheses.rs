//! Path constraints: what a branch tells the solver about a program point.
//!
//! Plan 97 (`docs/95 - 97 - Refinements.md`) leaf 4. Proof target 3 is
//! `get xs i` inside `if i < xs.len`, which can only be discharged if the
//! branch condition reaches the solver as a hypothesis. `hypotheses` gathers
//! those, outermost first, from `if` conditions and their `else`, `case` guards
//! and ladder rows, as fragment predicates.
//!
//! # A missing hypothesis is safe, a wrong one is not
//!
//! Every hypothesis is an assumption the solver will not question, so the rule
//! is one-sided: a condition outside the fragment contributes **nothing**, and
//! anything that might change or shadow a name a hypothesis mentions — a
//! rebinding, an assignment, a method call on it, passing it on (unless its
//! written type says a callee cannot change it, #248), a loop body
//! that runs again — drops that hypothesis. A construct the walk does not know
//! drops them all.
//!
//! Every fixture is a file under `tests/hypotheses/`, and marks its program
//! point with a call to `probe` (or `other`, for a second point).

use std::path::PathBuf;

use voltaic_ast::{FnDecl, Item, Program};
use voltaic_lattice::{Predicate, hypotheses, kinds_at, ranges_at};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> (String, Program) {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/hypotheses")
    .join(format!("{name}.vlt.md"));
  let source = read_page(&path).expect("the fixture should be readable");
  let program = parse_source(&source).expect("the fixture should parse");
  (source, program)
}

fn only_function(program: &Program) -> &FnDecl {
  program
    .items
    .iter()
    .find_map(|item| match item {
      Item::Fn(f) => Some(f),
      _ => None,
    })
    .expect("the fixture declares a function")
}

/// The hypotheses at the marker, rendered, outermost first.
fn at(name: &str, marker: &str) -> Vec<String> {
  let (source, program) = fixture(name);
  let point = source
    .find(&format!("{marker} "))
    .unwrap_or_else(|| panic!("{name}.vlt.md has no `{marker}` marker"));
  assert_eq!(
    source.matches(&format!("{marker} ")).count(),
    1,
    "{name}.vlt.md marks `{marker}` more than once"
  );
  hypotheses(only_function(&program), point)
    .iter()
    .map(Predicate::to_string)
    .collect()
}

/// Plan 97 §3's third target: the then-branch knows the condition.
#[test]
fn a_then_branch_assumes_its_condition() {
  assert_eq!(at("branches", "probe"), ["i < len xs"]);
}

#[test]
fn an_else_branch_assumes_the_negation() {
  assert_eq!(at("branches", "other"), ["i >= len xs"]);
}

#[test]
fn nested_branches_accumulate_outermost_first() {
  assert_eq!(at("nested", "probe"), ["i >= 0", "i < len xs"]);
}

#[test]
fn a_conjunction_is_split_and_its_negation_is_a_disjunction() {
  assert_eq!(at("conjunction", "probe"), ["i >= 0", "i < len xs"]);
  assert_eq!(at("conjunction", "other"), ["i < 0 or i >= len xs"]);
}

#[test]
fn a_negated_condition_flips_its_comparison() {
  assert_eq!(at("negation", "probe"), ["i >= len xs"]);
  assert_eq!(at("negation", "other"), ["i < len xs"]);
}

/// The one-sided rule: `i * j` is outside the fragment, so neither branch of
/// it learns anything, while the enclosing `i >= 0` is still known.
#[test]
fn a_condition_outside_the_fragment_contributes_nothing() {
  assert_eq!(at("outside_fragment", "probe"), ["i >= 0"]);
  assert_eq!(at("outside_fragment", "other"), ["i >= 0"]);
}

/// `i < n && f k` holds in the then-branch as two facts, one of which the
/// fragment can state. Its negation needs both, so the else-branch gets none.
#[test]
fn a_partly_admitted_condition_keeps_its_admitted_conjunct_and_negates_nothing() {
  assert_eq!(at("partial_conjunction", "probe"), ["i < n"]);
  assert!(at("partial_conjunction", "other").is_empty());
}

/// `xs` is a `&mut Vec i64`, so `f xs` may change its length: a name passed
/// on whose type does not rule that out is a name no longer known.
#[test]
fn a_name_passed_to_a_call_is_no_longer_known() {
  assert!(at("passed_on", "probe").is_empty());
}

/// #248: a parameter typed as a shared reference cannot be changed by a callee,
/// so `f xs` leaves `i < len xs` standing; `g i` passes a `usize`, which is
/// `Copy`, and leaves it standing too. Since #134 the calls in the condition
/// are hypotheses as well, as uninterpreted applications; the refinement stage
/// keeps them only where the function's row is empty.
#[test]
fn a_shared_reference_or_copy_parameter_passed_to_a_call_is_still_known() {
  assert_eq!(
    at("passed_shared", "probe"),
    ["i < len xs", "f xs == 1", "g i == 1"]
  );
}

/// The same for an `i64` parameter, which is `Copy`: `f i` cannot change `i`.
#[test]
fn a_copy_parameter_passed_to_a_call_is_still_known() {
  assert_eq!(at("passed_copy", "probe"), ["i < n", "f i == 1"]);
}

/// The type is the parameter's, so a name the body rebinds anywhere is no
/// longer known to have it, and passing it forgets it again.
#[test]
fn a_parameter_the_body_rebinds_is_forgotten_when_passed() {
  assert!(at("passed_shadowed", "probe").is_empty());
}

/// #248's second shape: a range over `xs.len ()` keeps its bound when the body
/// passes the shared reference `xs` and the binder to a call. The binder of an
/// integer range is `Copy` and the body never rebinds it.
#[test]
fn a_range_bound_by_a_shared_reference_survives_passing_it() {
  assert_eq!(at("for_range_passed", "probe"), ["0 <= i", "i < len xs"]);
}

/// A binder the body rebinds is not known to stay the range's integer, so
/// passing it forgets its bounds.
#[test]
fn a_range_binder_the_body_rebinds_is_forgotten_when_passed() {
  assert!(at("for_range_rebound", "probe").is_empty());
}

#[test]
fn a_case_arm_assumes_its_guard_and_the_failure_of_earlier_wildcard_guards() {
  assert_eq!(at("case_guards", "probe"), ["n <= 10", "n > 0"]);
  assert_eq!(at("case_guards", "other"), ["n <= 10", "n <= 0"]);
}

/// An earlier arm whose pattern can fail says nothing when it is skipped: its
/// guard may never have run.
#[test]
fn a_refutable_arm_s_guard_is_not_negated() {
  assert!(at("case_refutable", "probe").is_empty());
}

#[test]
fn a_pattern_binding_shadows_what_was_known_about_the_name() {
  assert!(at("case_binding", "probe").is_empty());
  assert_eq!(at("case_binding", "other"), ["n > 0"]);
}

#[test]
fn a_ladder_row_assumes_its_guard_and_the_failure_of_the_rows_above() {
  assert_eq!(at("ladder", "probe"), ["spend <= 100", "spend > 10"]);
  assert_eq!(at("ladder", "other"), ["spend <= 100", "spend <= 10"]);
}

#[test]
fn a_method_call_on_a_name_drops_what_was_known_about_it() {
  assert!(at("mutation", "probe").is_empty());
}

#[test]
fn a_rebinding_drops_what_was_known_about_the_name() {
  assert!(at("rebinding", "probe").is_empty());
}

#[test]
fn a_statement_that_touches_other_names_keeps_the_hypothesis() {
  assert_eq!(at("unrelated_statement", "probe"), ["i < len xs"]);
}

#[test]
fn a_while_body_assumes_its_condition_at_the_top_of_each_iteration() {
  assert_eq!(at("while_loop", "probe"), ["j < n"]);
}

/// The body of a loop runs again after its own later statements, so a name
/// the body assigns is not known at any point inside it.
#[test]
fn a_loop_body_that_assigns_a_name_drops_what_was_known_about_it() {
  assert!(at("loop_mutation", "probe").is_empty());
}

#[test]
fn a_lambda_body_keeps_what_its_definition_site_knew() {
  assert_eq!(at("lambda", "probe"), ["n > 0"]);
}

#[test]
fn negation_is_its_own_inverse_on_every_predicate() {
  for (name, marker) in [("conjunction", "other"), ("case_guards", "other")] {
    let (source, program) = fixture(name);
    let point = source.find(&format!("{marker} ")).expect("marked");
    for held in hypotheses(only_function(&program), point) {
      assert_eq!(held.negated().negated(), held, "{name}: {held}");
    }
  }
}

/// A skipped arm whose pattern is an integer literal, with no guard, means the
/// scrutinee is not that integer; the arm it matches knows it is.
#[test]
fn a_literal_arm_states_its_value_and_its_skipping_states_the_opposite() {
  assert_eq!(at("case_literal", "other"), ["n == 0"]);
  assert_eq!(at("case_literal", "probe"), ["n != 0"]);
}

#[test]
fn a_range_arm_states_its_bounds_and_its_skipping_their_negation() {
  assert_eq!(at("case_range", "probe"), ["n >= 1", "n <= 9"]);
  assert_eq!(at("case_range", "other"), ["n < 1 or n > 9"]);
}

/// `0 | k > 1` may have matched `0` and then failed its guard, so skipping it
/// says nothing about `n`.
#[test]
fn a_skipped_literal_arm_with_a_guard_says_nothing() {
  assert!(at("case_literal_guarded", "probe").is_empty());
}

/// `if i >= n` whose body returns: the statements after it run only when the
/// condition was false.
#[test]
fn an_early_exit_gives_the_rest_of_the_block_the_negation() {
  assert_eq!(at("early_exit", "probe"), ["i < n"]);
}

#[test]
fn a_branch_that_falls_through_gives_the_rest_of_the_block_nothing() {
  assert!(at("fall_through", "probe").is_empty());
}

#[test]
fn a_for_binder_over_a_range_is_within_its_bounds() {
  assert_eq!(at("for_range", "probe"), ["0 <= i", "i < n"]);
}

/// The bound is read once, before the first iteration, so a body that assigns
/// it leaves the binder's relation to the name unknown.
#[test]
fn a_range_bound_the_body_assigns_gives_no_bounds() {
  assert!(at("for_range_mutated", "probe").is_empty());
}

/// Industrial/voltaic#612: arithmetic in a condition is evaluated by Rust, so
/// each operation is recorded with the integer type it is computed in. The
/// type comes from a parameter the clause never rebinds or from `.len`; `k`
/// is a local with no written type, so its sum has none and is never assumed
/// to fit (doc 134 §3.2 rule 2).
#[test]
fn arithmetic_in_a_condition_carries_the_type_it_is_computed_in() {
  let (source, program) = fixture("arithmetic");
  let point = source.find("probe ").expect("a marker");
  let held = hypotheses(only_function(&program), point);
  let fits: Vec<String> = held
    .iter()
    .flat_map(Predicate::fits)
    .map(|fit| fit.described())
    .collect();
  assert_eq!(
    fits,
    [
      "`i + 1` in `usize`",
      "`k + 1`, whose integer type is not written"
    ]
  );
  let trusted: Vec<Predicate> = held.iter().map(Predicate::trusted).collect();
  assert!(trusted.iter().all(|p| p.fits().is_empty()));
}

/// Doc 134 §3.2 rule 3: a parameter with a written integer type is within its
/// type's range, and the length of a slice is at most `isize::MAX`. Only a
/// name the clause never rebinds is given either, so a shadowing local of
/// another type cannot borrow the parameter's range.
#[test]
fn a_typed_parameter_is_within_its_types_range() {
  let (source, program) = fixture("arithmetic");
  let point = source.find("probe ").expect("a marker");
  let f = only_function(&program);
  assert_eq!(
    kinds_at(f, point, &[]),
    [
      ("i".to_string(), "usize".to_string()),
      ("n".to_string(), "i32".to_string())
    ]
  );
  let ranges: Vec<String> = ranges_at(f, point, &[])
    .iter()
    .map(Predicate::to_string)
    .collect();
  assert_eq!(
    ranges,
    [
      "len xs >= 0",
      "len xs <= isize::MAX",
      "i >= usize::MIN",
      "i <= usize::MAX",
      "n >= i32::MIN",
      "n <= i32::MAX"
    ]
  );
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
