//! The solver boundary: SMT-LIB2 to a pinned external process, and a timeout
//! that is an answer.
//!
//! Plan 97 (`docs/95 - 97 - Refinements.md`) leaf 2. The decision procedure is
//! somebody else's code (doc 95 §2.1): Z3, run as a separate process speaking
//! SMT-LIB2 (`docs/COMPILER.md` §6 has the pin and its measured startup). What
//! this crate owns is the encoding and the policy around it, and the policy is
//! §1.4 point 3: **only `unsat` of the negated goal is a proof.** A timeout, an
//! `unknown`, a crash or a missing solver is never one.
//!
//! The tests that need Z3 find it the way the compiler does: `VOLTAIC_SOLVER`,
//! else `z3` on `PATH`. CI installs the pinned release; the dev shell carries
//! `pkgs.z3`. Without either they fail rather than skip, because a refinement
//! gate that quietly stops checking is the failure the plan exists to prevent.

use std::path::PathBuf;
use std::time::{Duration, Instant};

use voltaic_lattice::{Comparison, GRACE_MS, Predicate, Solver, Term, Verdict, encode};

fn below(left: Term, right: Term) -> Predicate {
  Predicate::compare(left, Comparison::Below, right)
}

fn at_least(left: Term, right: Term) -> Predicate {
  Predicate::compare(left, Comparison::AtLeast, right)
}

/// The hypotheses `i >= 0` and `i < xs.len`, which every positive case shares.
fn in_bounds() -> Vec<Predicate> {
  vec![
    at_least(Term::variable("i"), Term::literal(0)),
    below(Term::variable("i"), Term::length_of("xs")),
  ]
}

fn fixture(name: &str) -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/solver")
    .join(name)
}

/// The leaf's gate: a fixed query returns the expected verdict. `i < xs.len`
/// with `i >= 0` implies `xs.len > 0`.
#[test]
fn a_goal_the_hypotheses_imply_is_proved() {
  let goal = Predicate::compare(Term::length_of("xs"), Comparison::Above, Term::literal(0));
  assert_eq!(
    Solver::discover().prove(&in_bounds(), &goal),
    Verdict::Proved
  );
}

#[test]
fn a_goal_the_hypotheses_do_not_imply_is_refuted() {
  let goal = Predicate::compare(Term::variable("i"), Comparison::Above, Term::literal(5));
  assert_eq!(
    Solver::discover().prove(&in_bounds(), &goal),
    Verdict::Refuted
  );
}

/// A length is never negative, which the encoding states rather than leaving
/// to the hypotheses.
#[test]
fn a_length_is_known_to_be_non_negative() {
  let goal = at_least(Term::length_of("xs"), Term::literal(0));
  assert_eq!(Solver::discover().prove(&[], &goal), Verdict::Proved);
}

#[test]
fn a_disequality_and_a_disjunction_are_encoded() {
  let held = vec![Predicate::compare(
    Term::variable("n"),
    Comparison::Different,
    Term::literal(0),
  )];
  let goal = Predicate::Any(vec![
    below(Term::variable("n"), Term::literal(0)),
    Predicate::compare(Term::variable("n"), Comparison::Above, Term::literal(0)),
  ]);
  assert_eq!(Solver::discover().prove(&held, &goal), Verdict::Proved);
}

/// The encoding is the whole interface to the solver, so its shape is pinned:
/// one declaration per name, the length axiom, each hypothesis, the negated
/// goal, `check-sat`.
#[test]
fn the_encoding_declares_each_name_once_and_negates_the_goal() {
  let goal = at_least(
    Term::variable("i").scaled(-2).plus(&Term::literal(3)),
    Term::literal(0),
  );
  let script = encode(&in_bounds(), &goal);
  assert_eq!(
    script.matches("(declare-const |i| Int)").count(),
    1,
    "{script}"
  );
  assert_eq!(
    script.matches("(declare-const |len xs| Int)").count(),
    1,
    "{script}"
  );
  assert!(script.contains("(assert (>= |len xs| 0))"), "{script}");
  assert!(
    script.contains("(assert (not (>= (+ (* (- 2) |i|) 3) 0)))"),
    "{script}"
  );
  assert!(script.trim_end().ends_with("(check-sat)"), "{script}");
}

/// Plan 97 §5 criterion 3: a deliberately slow predicate **inside the
/// fragment** is not a pass. A market-split instance (four equal-sum rows over
/// thirty 0/1 unknowns, Cornuéjols and Dawande 1998) is linear integer
/// arithmetic and nothing else, and is notoriously hard for branch and bound:
/// measured against Z3 4.16.0 it answers `unknown` at a 3 s limit, where the
/// three-row instance answers in 53 ms.
#[test]
fn a_slow_query_inside_the_fragment_is_unanswered_and_never_proved() {
  let unknowns = 30;
  let mut held = Vec::new();
  for j in 0..unknowns {
    let x = Term::variable(&format!("x{j}"));
    held.push(at_least(x.clone(), Term::literal(0)));
    held.push(Predicate::compare(x, Comparison::AtMost, Term::literal(1)));
  }
  let mut seed: u64 = 12345;
  let mut rows = Vec::new();
  for _ in 0..4 {
    let mut sum = Term::literal(0);
    let mut total = 0;
    for j in 0..unknowns {
      seed = (seed * 1_103_515_245 + 12345) % 2_147_483_648;
      let a = i64::try_from((seed / 65536) % 100).expect("below 100");
      total += a;
      sum = sum.plus(&Term::variable(&format!("x{j}")).scaled(a));
    }
    rows.push(Predicate::compare(
      sum,
      Comparison::Same,
      Term::literal(total / 2),
    ));
  }
  let goal = Predicate::All(rows).negated();
  let solver = Solver {
    timeout_ms: 200,
    ..Solver::discover()
  };
  let started = Instant::now();
  let verdict = solver.prove(&held, &goal);
  assert!(matches!(verdict, Verdict::Unanswered(_)), "{verdict:?}");
  assert!(started.elapsed() < Duration::from_millis(200 + GRACE_MS + 2000));
}

/// The caller's deadline, not the solver's own `-t`, is what bounds the stage:
/// a process that never answers is killed and the query is unanswered.
#[test]
fn a_solver_that_never_answers_is_killed_at_the_deadline() {
  let solver = Solver {
    program: fixture("silent.sh"),
    timeout_ms: 50,
  };
  let started = Instant::now();
  let verdict = solver.prove(&in_bounds(), &Predicate::always());
  assert!(matches!(verdict, Verdict::Unanswered(_)), "{verdict:?}");
  assert!(
    started.elapsed() < Duration::from_secs(10),
    "took {:?}",
    started.elapsed()
  );
}

/// A missing solver is a diagnostic, never a pass (the owner's decision on
/// Industrial/voltaic#30, question 1).
#[test]
fn a_missing_solver_is_missing_and_never_proved() {
  let solver = Solver {
    program: fixture("no-such-solver"),
    timeout_ms: 50,
  };
  let verdict = solver.prove(&[], &Predicate::always());
  assert!(matches!(verdict, Verdict::Missing(_)), "{verdict:?}");
  assert!(!verdict.is_proved());
}
