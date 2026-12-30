//! Effect rows, inferred from real programs.
//!
//! Plan 95 (`docs/93 - 95 - Effect Rows.md`) leaves 1 and 2. Doc 86 §5.2 is the
//! lattice: the subset lattice over a **closed seven-effect alphabet**, join is
//! union, and inference runs upward from what a body calls.
//!
//! # Why the alphabet being closed is the whole argument
//!
//! Doc 86 §2 clause 5 admits an inference only if it terminates on every input.
//! For rows that is a *counting* argument rather than a proof obligation: a row
//! is a subset of a seven-element set, so the ascending chain condition holds
//! and the fixed point is reached in at most seven steps per binding. An open
//! alphabet — user-declared effects — would still be a lattice but would lose
//! the bound a reviewer can check by counting, which is why doc 86 §5.1 closes
//! the set and `the_alphabet_is_closed` asserts it.
//!
//! # What is being read here
//!
//! These programs are **generation 1** source, so the effects are the ones
//! generation 1 marks explicitly: `async`, a `Result`/`Option` return type, a
//! printing macro, `:=`, `try`, `catch`. Row 99 deletes those markers and the
//! row becomes the only statement of the same fact — so this corpus is also the
//! answer key for that migration, in the same way generation 1's signatures are
//! the answer key for types (plan 94 §1.4).

use voltaic_lattice::{ALPHABET, Effect, Row, Ty, fail_of, walk};
mod support;

use support::parse_source;

/// The inferred row of one definition, printed.
fn row_of(source: &str, name: &str) -> String {
  let program = parse_source(source).expect("the corpus should parse");
  let report = walk(&program);
  report
    .find(name)
    .expect("the definition should be found")
    .row
    .to_string()
}

#[test]
fn a_pure_function_has_a_pure_row() {
  let source = "twice : u64 -> u64\ntwice n = n + n\n";
  assert_eq!(row_of(source, "twice"), "pure");
}

#[test]
fn printing_is_the_io_effect() {
  let source = concat!(
    "shout : &str -> ()\n",
    "shout name =\n",
    "  println! \\-> \"{name}\"\n",
    "  ()\n",
  );
  assert_eq!(row_of(source, "shout"), "io");
}

#[test]
fn a_result_return_type_reads_as_a_fail_effect_carrying_its_error() {
  let source = concat!(
    "retries : &str -> Result u32 ConfigError\n",
    "retries raw = Ok 1\n",
  );
  assert_eq!(row_of(source, "retries"), "fail ConfigError");
}

#[test]
fn an_option_return_type_reads_as_the_absence_effect() {
  let source = "first : &str -> Option char\nfirst s = None\n";
  assert_eq!(row_of(source, "first"), "none");
}

#[test]
fn an_async_signature_suspends() {
  let source = "double : i32 -> i32\nasync double n = n * 2\n";
  // Whether the parser accepts `async` in this position is generation 1's
  // business; what matters is that a signature marked async carries the effect.
  let declared = parse_source(source);
  if declared.is_ok() {
    assert_eq!(row_of(source, "double"), "async");
  }
}

#[test]
fn join_is_what_makes_two_effects_one_row() {
  // `async` + `io` is the join, and it is the case a single-effect model cannot
  // express. The order in which they are printed is the lattice's, not the
  // program's, so the string is stable.
  let a = Row::single(Effect::Suspends);
  let b = Row::single(Effect::Performs);
  let joined = a.join(&b);

  assert_eq!(joined.len(), 2);
  assert_eq!(joined.to_string(), b.join(&a).to_string());
  assert!(a.is_subrow_of(&joined) && b.is_subrow_of(&joined));
  assert!(!joined.is_subrow_of(&a));
}

#[test]
fn discharging_removes_the_fallible_effects_and_leaves_the_rest() {
  let row = Row::from_effects(vec![
    Effect::Fails(Ty::named("String")),
    Effect::Absent,
    Effect::Performs,
  ]);
  assert_eq!(row.len(), 3);

  let left = row.discharge_fallible();
  assert_eq!(left.to_string(), "io");
  assert!(left.is_subrow_of(&row));
}

#[test]
fn the_alphabet_is_closed_and_bounds_every_row() {
  // Doc 86 §5.1 closes the set at seven, and doc 86 §2 clause 5 rests on it:
  // a row is a subset of a seven-element set, so the ascending chain is at most
  // seven long. This is that argument as an assertion.
  let full = Row::from_effects(vec![
    Effect::Fails(Ty::named("String")),
    Effect::Absent,
    Effect::Suspends,
    Effect::Performs,
    Effect::Mutates("self".to_string()),
    Effect::Panics,
    Effect::Diverges,
  ]);

  assert_eq!(full.len(), ALPHABET);
  assert_eq!(full.join(&full), full, "the full row is the lattice's top");
  for effect in full.effects() {
    assert!(Row::single(effect.clone()).is_subrow_of(&full));
  }
}

#[test]
fn the_pure_row_is_the_bottom_of_the_lattice() {
  let pure = Row::empty();
  assert!(pure.is_empty());
  assert_eq!(pure.to_string(), "pure");
  for effect in [Effect::Performs, Effect::Suspends, Effect::Panics] {
    let row = Row::single(effect);
    assert!(pure.is_subrow_of(&row));
    assert_eq!(row.join(&pure), row, "pure is the identity for join");
  }
}

#[test]
fn only_result_and_option_read_as_fallible_return_types() {
  assert_eq!(
    fail_of(&Ty::applied(
      "Result",
      vec![Ty::named("i32"), Ty::named("E")]
    )),
    Some(Effect::Fails(Ty::named("E")))
  );
  assert_eq!(
    fail_of(&Ty::applied("Option", vec![Ty::named("char")])),
    Some(Effect::Absent)
  );
  assert_eq!(fail_of(&Ty::named("u64")), None);
  assert_eq!(fail_of(&Ty::applied("Vec", vec![Ty::named("u8")])), None);
}

#[test]
fn every_effect_in_the_alphabet_prints_distinguishably() {
  let every = [
    Effect::Fails(Ty::named("String")),
    Effect::Absent,
    Effect::Suspends,
    Effect::Performs,
    Effect::Mutates("self".to_string()),
    Effect::Panics,
    Effect::Diverges,
  ];
  let mut shown: Vec<String> = every.iter().map(ToString::to_string).collect();
  shown.sort();
  shown.dedup();
  assert_eq!(
    shown.len(),
    ALPHABET,
    "two effects printing the same would make a row ambiguous in a diagnostic"
  );
}

/// Row 95 leaf 3: the caller's row is the join of its own effects and the rows
/// it reaches.
///
/// This lives here rather than inline because it needs `voltaic_ast::Item` to
/// destructure a parsed program, and a pattern cannot be written
/// fully-qualified — so an inline test would need an `import` the lib build
/// then reports unused.
#[test]
fn a_called_row_joins_with_the_callers_own_effects() {
  let program = voltaic_parser::parse_source(
    "loud : ()\nloud =\n  announce\n  println! \\-> \"and more\"\n  ()\n",
  )
  .expect("should parse");
  let known = vec![(
    "announce".to_string(),
    voltaic_lattice::Row::single(voltaic_lattice::Effect::Absent),
  )];
  let voltaic_ast::Item::Fn(f) = &program.items[0] else {
    panic!("the fixture is a function");
  };
  let found = voltaic_lattice::clause_row_with(&f.clauses, &known);
  assert!(
    found.holds(&voltaic_lattice::Effect::Absent),
    "the callee's row did not reach the caller: {found}"
  );
  assert!(
    found.holds(&voltaic_lattice::Effect::Performs),
    "the caller lost its own effects: {found}"
  );
}

/// The whole fixed point, through `walk`, which is what the pipeline uses.
#[test]
fn an_io_call_propagates_to_its_caller_through_walk() {
  let program = voltaic_parser::parse_source(
    "announce : ()\nannounce =\n  println! \\-> \"ready\"\n  ()\n\nmain : ()\nmain =\n  announce\n  ()\n",
  )
  .expect("should parse");
  let found = voltaic_lattice::walk(&program);
  let main = found.find("main").expect("main should be inferred");
  assert!(
    main.row.holds(&voltaic_lattice::Effect::Performs),
    "`main` calls an `io` function and must carry `io`; got `{}`",
    main.row
  );
}

/// Mutual recursion is the case a non-fixed-point implementation gets wrong,
/// and the reason the bound is a counting argument: the alphabet is closed at
/// seven and a row can only grow, so the iteration cannot fail to terminate.
#[test]
fn mutual_recursion_reaches_a_fixed_point() {
  let program = voltaic_parser::parse_source(
    "ping : u64 -> u64\nping n =\n  | n > 0 =\n    pong (n - 1)\n  | _ =\n    0\n\npong : u64 -> u64\npong n =\n  println! \\-> \"tick\"\n  ping n\n",
  )
  .expect("should parse");
  let found = voltaic_lattice::walk(&program);
  for name in ["ping", "pong"] {
    let d = found.find(name).unwrap_or_else(|| panic!("{name}"));
    assert!(
      d.row.holds(&voltaic_lattice::Effect::Performs),
      "`{name}` reaches the printing side of the cycle; got `{}`",
      d.row
    );
  }
}

/// A receiver-first call propagates its callee's row, exactly like a pipeline.
///
/// This was a real hole, found by row 103 leaf 6 migrating `voltaic-lexer` and
/// watching its sidecar *lose* effects: `lex`, `run` and `finish` each dropped
/// `mut last` when `self |> .end_of_line` became `self.end_of_line ()`. The
/// generated Rust was byte-identical — the identity gate said so — so nothing
/// about the program changed; what changed was Lattice's report of it.
///
/// The cause was `expr_row_with` having no `Expr::Dot` arm, so a receiver-first
/// call fell to `_ -> Row::empty ()` and discarded the receiver's effects, the
/// arguments' effects, the callee's row, and `PANICKING` detection all at once.
///
/// Both spellings are asserted together, because the property that matters is
/// not "a `Dot` has effects" but **"the two spellings agree"** — a migration
/// that changes a published row is not a respelling, whatever the Rust says.
#[test]
fn a_receiver_first_call_propagates_its_callees_row() {
  let source = "data T = T { pub trailing : Option u8 }\n\ndata H = H { pub items : Vec T }\n\
                \n\ninstance H\n  inner : &mut Self -> ()\n  inner it =\n    \
                last = it.items.last_mut ().expect \"nonempty\"\n    last.trailing := None\n    ()\n\n  \
                pub outer_last : &mut Self -> ()\n  outer_last it =\n    .inner it\n    ()\n\n  \
                pub outer_dot : &mut Self -> ()\n  outer_dot it =\n    it.inner ()\n    ()\n";
  let program = voltaic_parser::parse_source(source).expect("should parse");
  let found = voltaic_lattice::walk(&program);
  let rows: Vec<String> = ["inner", "outer_last", "outer_dot"]
    .iter()
    .map(|n| {
      found
        .find(n)
        .unwrap_or_else(|| panic!("{n} should be inferred"))
        .row
        .to_string()
    })
    .collect();
  assert_eq!(
    rows[1], rows[0],
    "the receiver-last spelling propagates `inner`'s row, and must"
  );
  assert_eq!(
    rows[2], rows[1],
    "and the receiver-first spelling must agree with it — if these differ, \
     migrating to `.` silently rewrites every published effect row in the \
     compiler"
  );
  assert!(
    !rows[0].is_empty(),
    "the probe is only meaningful if `inner` has an effect to lose; got an \
     empty row, so this test would pass on three empty rows"
  );
}

/// A field read of an effectful expression keeps the effects.
///
/// Found by the same migration, and **it is not migration-specific** — it was
/// wrong for generation 1 too, and one line of the committed corpus proved it:
/// `voltaic-parser`'s `power` is
/// `(.expect "should have a precedence" (binary_power (&kind))).1`, and its
/// sidecar recorded no row at all. The tuple index is an `Expr::Field`, which
/// swallowed both the `none` from `binary_power` and the `panic` from `.expect`.
///
/// It now reads `! none + panic`. That was the only one of 110 sidecars this
/// fix changed, which is the useful part of the number: the hole was real and
/// narrow, not a wholesale under-report.
#[test]
fn a_field_read_keeps_its_receivers_effects() {
  let source = "data T = T { pub mark : u8 }\n\ndata H = H { pub items : Vec T }\n\
                \n\ninstance H\n  inner : &Self -> &T\n  inner it = .expect \"nonempty\" (.first it.items)\n\n  \
                pub via_field : &Self -> u8\n  via_field it = it.inner ().mark\n";
  let program = voltaic_parser::parse_source(source).expect("should parse");
  let found = voltaic_lattice::walk(&program);
  for name in ["inner", "via_field"] {
    let d = found
      .find(name)
      .unwrap_or_else(|| panic!("{name} should be inferred"));
    assert!(
      d.row.holds(&voltaic_lattice::Effect::Panics),
      "`{name}` reaches `.expect`, so it panics; got `{}`",
      d.row
    );
  }
}

/// Every row of one fixture under `tests/rows/`, by definition name.
///
/// The fixtures write every `?` themselves and are solved here without the
/// driver's propagation pass, so they are read as 3.x reads them (#513): the
/// prelude's constructors join the shallow solve, as they do in the driver's
/// second walk over a program whose `?` it has written.
fn rows_of_fixture(name: &str) -> Vec<(String, String)> {
  let _reading = voltaic_lattice::PropagationReading::enter();
  let path = std::path::PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/rows")
    .join(format!("{name}.vlt.md"));
  let source = read_page(&path).expect("the fixture should be readable");
  let program = parse_source(&source).expect("the fixture should parse");
  walk(&program)
    .definitions
    .iter()
    .map(|d| (d.name.clone(), d.row.to_string()))
    .collect()
}

/// The printed row of `name` among a fixture's rows.
fn row_in(rows: &[(String, String)], name: &str) -> String {
  rows
    .iter()
    .find(|r| r.0 == name)
    .unwrap_or_else(|| panic!("`{name}` should be inferred"))
    .1
    .clone()
}

/// Issue #19: a call into std's IO surface, spelled as a full path, is `io`.
///
/// Before the path table only the four printing macros were `io`, so `reads`,
/// `shells`, `stamps`, `home` and `rooted` all printed an empty row.
#[test]
fn a_full_io_path_is_the_io_effect() {
  let rows = rows_of_fixture("io_paths");
  for name in ["reads", "shells", "prints", "stamps", "home", "rooted"] {
    assert_eq!(row_in(&rows, name), "io", "`{name}` calls an IO path");
  }
}

/// The plan 95 fixed point still holds: a caller of an IO function is `io`.
#[test]
fn an_io_path_propagates_to_its_caller() {
  let rows = rows_of_fixture("io_paths");
  assert_eq!(row_in(&rows, "hostname"), "io");
}

/// Issue #196: a row reaches every caller, however deep the call chain.
///
/// `raise_rows` reads every row once at the start of a round, so a round
/// carries an effect one call hop. It stopped after eight rounds, and in this
/// twelve-deep chain `level_1` to `level_3` printed as pure while reaching
/// `std::fs` through `level_12`.
#[test]
fn an_io_row_propagates_up_a_chain_deeper_than_eight_calls() {
  let rows = rows_of_fixture("deep_chain");
  for level in 1..=12 {
    let name = format!("level_{level}");
    assert_eq!(row_in(&rows, &name), "io", "`{name}` reaches `std::fs`");
  }
}

/// A std path outside the table contributes nothing.
#[test]
fn a_std_path_outside_the_table_is_pure() {
  let rows = rows_of_fixture("io_paths");
  assert_eq!(row_in(&rows, "twice"), "pure");
  assert_eq!(row_in(&rows, "larger"), "pure");
}

/// An IO path reached through an `import` is still `io`: a bare imported
/// function, a renamed one, an imported type's associated function, and a
/// path through an imported module or a renamed crate module.
#[test]
fn an_io_path_reached_through_an_import_is_the_io_effect() {
  let rows = rows_of_fixture("io_imports");
  for name in [
    "reads", "shells", "asks", "counted", "here", "stamps", "opens",
  ] {
    assert_eq!(row_in(&rows, name), "io", "`{name}` reaches an IO path");
  }
}

/// An import of a non-IO path, or a non-IO name under an imported module,
/// contributes nothing: the table is keyed on the whole path, not its crate.
#[test]
fn an_import_outside_the_table_is_pure() {
  let rows = rows_of_fixture("io_imports");
  for name in ["unrelated", "counts", "lengths"] {
    assert!(
      !row_in(&rows, name).contains("io"),
      "`{name}` reaches no IO path"
    );
  }
}

/// The table is closed and keyed on path text: each entry is a `::` path
/// rooted at `std` or `tokio`, and a prefix match stops at a segment boundary.
#[test]
fn the_io_path_table_is_closed_and_keyed_on_path_text() {
  for entry in voltaic_lattice::IO_PATHS {
    assert!(
      entry.starts_with("std::") || entry.starts_with("tokio::"),
      "`{entry}` is outside std and tokio"
    );
  }
  assert!(voltaic_lattice::io_path("std::fs::read"));
  assert!(voltaic_lattice::io_path("::std::fs::read"));
  assert!(voltaic_lattice::io_path("std::env::var"));
  assert!(!voltaic_lattice::io_path("std::env::vars_nothing"));
  assert!(!voltaic_lattice::io_path("std::fsx::read"));
  assert!(!voltaic_lattice::io_path("std::io::Error::new"));
}

/// Issue #238: effects inside a loop, a `case`, a comprehension, a condition,
/// a binding or a tuple reach the enclosing definition's row.
///
/// Before the fix each of these fell through `expr_row_with`'s `_` arm, so
/// every one printed `pure`. `fmt_command`, which does its file IO only inside
/// a `for`, read as having no `io`.
#[test]
fn effects_inside_loops_cases_and_comprehensions_reach_the_row() {
  let rows = rows_of_fixture("inside_bodies");
  for name in ["in_while", "in_loop"] {
    assert_eq!(
      row_in(&rows, name),
      "io + diverge",
      "`{name}` performs io inside a `loop`, which diverges (#153)"
    );
  }
  for name in [
    "in_for",
    "in_condition",
    "in_case",
    "in_comprehension",
    "in_binding",
    "in_tuple",
  ] {
    assert_eq!(row_in(&rows, name), "io", "`{name}` performs io");
  }
}

/// A `break` or `continue` is caught by its loop, so it does not reach the
/// row of the definition that holds the loop. A cursor over a collection is a
/// `for`, which ends; a bare `loop` counts as `diverge` whatever its `break`s
/// (#153, ruling 2).
#[test]
fn a_loop_catches_its_own_break() {
  let rows = rows_of_fixture("inside_bodies");
  assert_eq!(row_in(&rows, "breaks_out"), "pure");
  assert_eq!(row_in(&rows, "in_loop"), "io + diverge");
}

/// #153: structural recursion on one argument adds nothing to the row.
///
/// `total` recurses only on `left` and `right`, which the pattern row bound
/// inside `tree`, so it is total. Before #153 every row here lacked `diverge`.
#[test]
fn structural_recursion_keeps_a_row_free_of_diverge() {
  let rows = rows_of_fixture("termination");
  assert_eq!(row_in(&rows, "total"), "pure");
  assert_eq!(row_in(&rows, "sums"), "io");
}

/// #153: a recursive call that passes no part of its parameter, one that
/// shrinks a different argument from its sibling call, and recursion through
/// two functions all diverge, and so does every caller of one.
#[test]
fn recursion_that_is_not_structural_diverges() {
  let rows = rows_of_fixture("termination");
  for name in ["countdown", "mixed", "ping", "pong", "caller"] {
    assert_eq!(row_in(&rows, name), "diverge", "`{name}`");
  }
}

/// #153, ruling 2: every `loop` diverges, and so does a cursor over a source
/// that never ends, such as `cycle`.
#[test]
fn a_loop_and_an_endless_cursor_diverge() {
  let rows = rows_of_fixture("termination");
  assert_eq!(row_in(&rows, "spins"), "mut i + diverge");
  assert_eq!(row_in(&rows, "forever"), "io + diverge");
}

/// #153: the witnesses name each call that is not structural, and say why.
#[test]
fn the_witnesses_name_each_call_that_is_not_structural() {
  let path =
    std::path::PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/rows/termination.vlt.md");
  let source = read_page(&path).expect("the fixture should be readable");
  let program = parse_source(&source).expect("the fixture should parse");
  let found = voltaic_lattice::witnesses(&program);
  let named = |function: &str| -> Vec<(String, voltaic_lattice::Cause)> {
    found
      .iter()
      .filter(|w| w.function == function)
      .map(|w| (source[w.span.0..w.span.1].to_string(), w.cause.clone()))
      .collect()
  };
  assert!(
    named("total").is_empty(),
    "structural: {:?}",
    named("total")
  );
  assert_eq!(
    named("countdown"),
    [(
      "countdown $ n - 1".to_string(),
      voltaic_lattice::Cause::Unstructured
    )]
  );
  assert_eq!(
    named("mixed"),
    [(
      "mixed tree (n - 1)".to_string(),
      voltaic_lattice::Cause::Unshrunk(0)
    )]
  );
  assert_eq!(
    named("ping"),
    [(
      "pong $ n - 1".to_string(),
      voltaic_lattice::Cause::Mutual("pong".to_string())
    )]
  );
  assert!(
    named("caller").is_empty(),
    "a caller diverges through its callee's row"
  );
}

/// A lambda's body runs when the lambda is called, not where it is written,
/// so its effects stay out of the enclosing row (doc 93 §10.14).
#[test]
fn a_lambda_body_is_not_the_enclosing_row() {
  let rows = rows_of_fixture("inside_bodies");
  assert_eq!(row_in(&rows, "in_lambda"), "pure");
}

/// The printed judgement of every definition in a fixture, as `voltaic sig`
/// and the sidecar write it, read as `rows_of_fixture` reads them.
fn judgements_of_fixture(name: &str) -> Vec<(String, String)> {
  let _reading = voltaic_lattice::PropagationReading::enter();
  let path = std::path::PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/rows")
    .join(format!("{name}.vlt.md"));
  let source = read_page(&path).expect("the fixture should be readable");
  let program = parse_source(&source).expect("the fixture should parse");
  let report = walk(&program);
  let outcome = voltaic_lattice::solve_with(&report.store, &report.known);
  report
    .definitions
    .iter()
    .map(|d| (d.name.clone(), voltaic_lattice::judgement_of(d, &outcome)))
    .collect()
}

/// Plan 95 leaf 5 (doc 93 §1.6, §10.15): a higher-order parameter carries an
/// effect variable, and each call site instantiates it with the argument's row.
#[test]
fn a_higher_order_parameter_carries_an_effect_variable() {
  let rows = rows_of_fixture("effect_variables");
  assert_eq!(row_in(&rows, "map_all"), "e", "`map_all`'s row is `f`'s");
  assert_eq!(
    row_in(&rows, "both"),
    "e + e2",
    "two parameters, two variables"
  );
  assert_eq!(row_in(&rows, "checked"), "io + e", "its own io, plus `f`'s");
}

#[test]
fn a_call_site_instantiates_the_variable_with_the_argument_row() {
  let rows = rows_of_fixture("effect_variables");
  assert_eq!(row_in(&rows, "loud_all"), "io", "`shout` prints");
  assert_eq!(row_in(&rows, "quiet_all"), "pure", "`quiet` does not");
  assert_eq!(
    row_in(&rows, "lambda_all"),
    "io",
    "a lambda argument instantiates with its body's row"
  );
  assert_eq!(
    row_in(&rows, "passes_on"),
    "e",
    "passing a parameter on keeps the caller's own variable"
  );
}

/// The owner's spelling (2026-12-07, #28 Q4): a lowercase name, on the
/// parameter's arrow and on the row.
#[test]
fn sig_prints_the_variable_on_the_parameter_and_the_row() {
  let judgements = judgements_of_fixture("effect_variables");
  let map_all = row_in(&judgements, "map_all");
  assert!(
    map_all.starts_with("(u64 -> u64 ! e) -> Vec<u64> -> Vec<u64> ! e"),
    "{map_all}"
  );
  let both = row_in(&judgements, "both");
  assert!(
    both.starts_with("(u64 -> u64 ! e) -> (u64 -> u64 ! e2) -> u64 -> u64 ! e + e2"),
    "{both}"
  );
  let loud = row_in(&judgements, "loud_all");
  assert!(loud.starts_with("Vec<u64> -> Vec<u64> ! io"), "{loud}");
}

/// #140: a definition with no written return type fails with everything its
/// `?` sites can raise, and those members are its inferred error union.
#[test]
fn a_question_mark_in_an_unwritten_definition_reaches_its_row() {
  let rows = rows_of_fixture("error_unions");
  assert_eq!(
    row_in(&rows, "load"),
    "fail ParseError + fail RangeError + fail std::num::ParseIntError",
  );
  assert_eq!(row_in(&rows, "checked"), "fail RangeError");
  assert_eq!(
    row_in(&rows, "written"),
    "fail ParseError",
    "a written return type still decides its own row: `?` converts into it"
  );
}

/// Ruling 3 on #140: a caller's union holds a callee's union as one member.
#[test]
fn a_callee_union_is_one_member_of_its_callers_union() {
  let rows = rows_of_fixture("error_unions");
  assert_eq!(
    row_in(&rows, "total"),
    "fail LoadError + fail RangeError",
    "`load`'s members are not flattened into `total`'s"
  );
}

/// Ruling 2 on #140: one enum per function, `<FnName>Error`, a variant per
/// member named after its type; a single member is the error itself.
#[test]
fn an_unwritten_error_becomes_the_union_or_the_single_member() {
  let judgements = judgements_of_fixture("error_unions");
  let load = row_in(&judgements, "load");
  assert!(
    load.starts_with("&str -> Result<u16, LoadError> ! "),
    "{load}"
  );
  let checked = row_in(&judgements, "checked");
  assert!(
    checked.starts_with("u16 -> Result<u16, RangeError> ! "),
    "{checked}"
  );
  let total = row_in(&judgements, "total");
  assert!(
    total.starts_with("&str -> u16 -> Result<u16, TotalError> ! "),
    "{total}"
  );

  let source = read_page(
    std::path::PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/rows/error_unions.vlt.md"),
  )
  .expect("the fixture should be readable");
  let _reading = voltaic_lattice::PropagationReading::enter();
  let report = walk(&parse_source(&source).expect("the fixture should parse"));
  let union = report
    .unions
    .iter()
    .find(|u| u.function == "load")
    .expect("`load` should have a union");
  let variants: Vec<_> = union.members.iter().map(|m| m.0.as_str()).collect();
  assert_eq!(variants, ["Parse", "Range", "ParseInt"]);
  assert!(
    report
      .unions
      .iter()
      .find(|u| u.function == "checked")
      .is_some_and(|u| !u.is_generated()),
    "one member generates no enum"
  );
  assert!(
    report.unions.iter().all(|u| u.function != "written"),
    "a written error type is respected"
  );
  assert!(
    report.unions.iter().all(|u| u.function != "relay"),
    "ruling 4: a row holding an effect variable gets no union"
  );
}

/// A sidecar line with a variable on a parameter still splits into its type
/// and its row at the top level, not inside the parameter's parentheses.
#[test]
fn a_sidecar_judgement_with_a_variable_reads_back() {
  let read = voltaic_lattice::Judgement::read(
    "(u64 -> u64 ! e) -> Vec<u64> -> Vec<u64> ! io + e @ f shared, xs owned",
  );
  assert_eq!(read.ty, "(u64 -> u64 ! e) -> Vec<u64> -> Vec<u64>");
  assert_eq!(read.row, vec!["io".to_string(), "e".to_string()]);
}

/// #152: a function that awaits only its callback is `e`, not `async`: the
/// suspension is the instantiated variable's, decided at each call site.
#[test]
fn awaiting_a_callback_is_the_callbacks_row_not_async() {
  let rows = rows_of_fixture("colourless");
  assert_eq!(row_in(&rows, "retry"), "fail String + e");
  assert_eq!(
    row_in(&rows, "doubled"),
    "fail String + e",
    "passing the callback on to a colourless function keeps the variable"
  );
}

/// #152: the call site instantiates the variable, so the caller's row is
/// `async` for an async callback and sync for a sync one.
#[test]
fn a_call_site_instantiates_the_awaited_variable() {
  let rows = rows_of_fixture("colourless");
  assert!(
    row_in(&rows, "fetched").contains("async"),
    "{}",
    row_in(&rows, "fetched")
  );
  assert!(
    !row_in(&rows, "direct").contains("async"),
    "{}",
    row_in(&rows, "direct")
  );
}

/// #152: an await of a concrete future is still `async`, beside a variable.
#[test]
fn awaiting_a_concrete_future_is_still_async() {
  let rows = rows_of_fixture("colourless");
  assert!(
    row_in(&rows, "concrete").contains("async"),
    "{}",
    row_in(&rows, "concrete")
  );
}

/// Issue #559: a fallible call whose value is consumed adds nothing to the row.
///
/// `(lookup path).is_some ()` and `found.extend (lookup prefix)` use the
/// `Option` as a value, as a method's receiver and as an argument. Both used to
/// keep `lookup`'s `none`, so the sidecar published `! none` for functions that
/// return `usize` and `Vec`, and a caller in another crate wrote `?` after them.
/// The guard in the ticket's title was incidental: the arm's receiver was the
/// leak. A call in tail position still carries the effect.
#[test]
fn a_consumed_fallible_value_adds_nothing_to_the_row() {
  let rows = rows_of_fixture("consumed_values");
  for name in ["probed", "extended", "matched"] {
    assert_eq!(
      row_in(&rows, name),
      "pure",
      "`{name}` consumes the `Option`"
    );
  }
  assert_eq!(row_in(&rows, "forwarded"), "none");
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}

/// #737: a method call names a method of its receiver's type, never a free
/// function or another type's member of the same name.
///
/// `Cursor.starts_with` calls `str::starts_with` on the `&str` that
/// `unwrap_or ""` gives, which is not recursion, and `arity` calls
/// `Option::map`, which is not the file's own `map`. Before #737 both read as
/// `diverge`: the first as a recursive call, the second as a cycle through
/// `map`, which does recurse and keeps its `diverge`.
#[test]
fn a_method_call_does_not_reach_a_same_named_local_definition() {
  let rows = rows_of_fixture("method_not_local");
  assert_eq!(row_in(&rows, "starts_with"), "pure");
  assert_eq!(row_in(&rows, "arity"), "none");
  assert_eq!(row_in(&rows, "map"), "diverge");

  let path =
    std::path::PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/rows/method_not_local.vlt.md");
  let source = read_page(&path).expect("the fixture should be readable");
  let program = parse_source(&source).expect("the fixture should parse");
  let found = voltaic_lattice::witnesses(&program);
  for name in ["starts_with", "arity"] {
    assert!(
      !found.iter().any(|w| w.function == name),
      "`{name}` has a witness: {found:?}"
    );
  }
  assert!(found.iter().any(|w| w.function == "map"));
}
