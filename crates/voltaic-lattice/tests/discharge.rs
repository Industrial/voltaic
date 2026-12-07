//! Discharge: what each of doc 93 §1.3's four forms removes from a row, and
//! which Rust lowering each one picks (plan 95 leaf 3, Industrial/voltaic#28).
//!
//! These are the row engine's half of the leaf. Row 99 wave 7 owns the
//! spelling (`e else v`, `e else x -> body`, `e.must`, `~e`), and it reads both
//! answers from here. The table these tests check:
//!
//! | Form | Discharges | Lowers to |
//! |---|---|---|
//! | `e else v` | `fail`, `none` | `unwrap_or`, `unwrap_or_else`, or a `match` |
//! | `e else x -> body` | `fail` | `unwrap_or_else`, or a `match` |
//! | `e.must` | `fail`, `none` | `unwrap`, and adds `panic` |
//! | `~e` | `fail`, `none` | nothing: the row becomes a value |
//!
//! `else` gets one test per lowering, because §4 leaf 3 names the two ways to
//! get it wrong. Picking `unwrap_or` where a `match` is needed is a compile
//! error in the output. Picking a `match` where `unwrap_or` would do is a
//! quality regression.

use voltaic_lattice::{Discharge, Effect, Lowering, Row, Ty};

fn fails(error: &str) -> Effect {
  Effect::Fails(Ty::named(error))
}

fn row(effects: Vec<Effect>) -> Row {
  Row::from_effects(effects)
}

#[test]
fn else_with_a_value_discharges_fail_and_none_and_keeps_the_rest() {
  let subject = row(vec![fails("String"), Effect::Absent, Effect::Performs]);
  assert_eq!(
    Discharge::Fallback.applied(&subject),
    Row::single(Effect::Performs)
  );
}

#[test]
fn the_parse_example_is_pure_after_else() {
  let parse_it = Row::single(fails("String"));
  assert!(Discharge::Fallback.applied(&parse_it).is_empty());
}

#[test]
fn else_with_a_handler_discharges_fail_only() {
  let subject = row(vec![fails("String"), Effect::Absent]);
  assert_eq!(
    Discharge::Handler.applied(&subject),
    Row::single(Effect::Absent)
  );
}

#[test]
fn must_discharges_fail_and_none_and_adds_panic() {
  let subject = row(vec![fails("String"), Effect::Absent, Effect::Suspends]);
  assert_eq!(
    Discharge::Must.applied(&subject),
    row(vec![Effect::Suspends, Effect::Panics])
  );
}

#[test]
fn reify_turns_fail_and_none_into_a_value_and_keeps_the_rest() {
  let subject = row(vec![fails("String"), Effect::Absent, Effect::Performs]);
  assert_eq!(
    Discharge::Reify.applied(&subject),
    Row::single(Effect::Performs)
  );
}

#[test]
fn else_with_a_pure_value_on_one_layer_is_unwrap_or() {
  let subject = Row::single(fails("String"));
  assert_eq!(
    Discharge::Fallback.lowering(&subject, &Row::empty()),
    Some(Lowering::UnwrapOr)
  );
  assert_eq!(
    Discharge::Fallback.lowering(&Row::single(Effect::Absent), &Row::empty()),
    Some(Lowering::UnwrapOr)
  );
}

#[test]
fn else_with_an_effectful_value_is_unwrap_or_else_so_the_effect_runs_only_on_failure() {
  let subject = Row::single(Effect::Absent);
  assert_eq!(
    Discharge::Fallback.lowering(&subject, &Row::single(Effect::Performs)),
    Some(Lowering::UnwrapOrElse)
  );
}

#[test]
fn else_over_two_fallible_layers_is_a_match() {
  let subject = row(vec![fails("String"), Effect::Absent]);
  assert_eq!(
    Discharge::Fallback.lowering(&subject, &Row::empty()),
    Some(Lowering::Match)
  );
}

#[test]
fn else_whose_value_breaks_out_is_a_match_because_a_closure_cannot() {
  let subject = Row::single(Effect::Absent);
  assert_eq!(
    Discharge::Fallback.lowering(&subject, &Row::single(Effect::Diverges)),
    Some(Lowering::Match)
  );
}

#[test]
fn a_handler_on_one_error_type_is_unwrap_or_else() {
  let subject = row(vec![fails("ParseIntError"), Effect::Performs]);
  assert_eq!(
    Discharge::Handler.lowering(&subject, &Row::single(Effect::Performs)),
    Some(Lowering::UnwrapOrElse)
  );
}

#[test]
fn a_handler_over_two_error_types_is_a_match() {
  let subject = row(vec![fails("ParseIntError"), fails("String")]);
  assert_eq!(
    Discharge::Handler.lowering(&subject, &Row::empty()),
    Some(Lowering::Match)
  );
}

#[test]
fn must_is_unwrap_and_reify_lowers_to_nothing() {
  let subject = Row::single(Effect::Absent);
  assert_eq!(
    Discharge::Must.lowering(&subject, &Row::empty()),
    Some(Lowering::Unwrap)
  );
  assert_eq!(
    Discharge::Reify.lowering(&subject, &Row::empty()),
    Some(Lowering::Reified)
  );
}

#[test]
fn a_form_with_nothing_to_discharge_has_no_lowering() {
  let pure = Row::single(Effect::Performs);
  for form in [
    Discharge::Fallback,
    Discharge::Handler,
    Discharge::Must,
    Discharge::Reify,
  ] {
    assert_eq!(form.lowering(&pure, &Row::empty()), None, "{form:?}");
  }
  assert_eq!(
    Discharge::Handler.lowering(&Row::single(Effect::Absent), &Row::empty()),
    None,
    "a handler binds an error, and `none` carries none"
  );
}
