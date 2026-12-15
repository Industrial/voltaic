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

use voltaic_lattice::{
  Bits, Comparison, GRACE_MS, LOGIC, Predicate, Session, Solver, Term, Verdict, bits_fit, encode,
  encode_bits, query, query_bits,
};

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

fn f_of(name: &str) -> Term {
  Term::application("f", vec![Term::variable(name)])
}

/// #134: a function named in a predicate is an uninterpreted symbol, so the
/// solver knows congruence and nothing else. `x == y` and `f x > 0` give
/// `f y > 0`.
#[test]
fn an_application_is_congruent_and_never_unfolded() {
  let held = vec![
    Predicate::compare(Term::variable("x"), Comparison::Same, Term::variable("y")),
    Predicate::compare(f_of("x"), Comparison::Above, Term::literal(0)),
  ];
  let goal = Predicate::compare(f_of("y"), Comparison::Above, Term::literal(0));
  assert_eq!(Solver::discover().prove(&held, &goal), Verdict::Proved);
}

/// Without `x == y` nothing relates `f x` to `f y`: the symbol is never
/// unfolded, whatever `f`'s body says.
#[test]
fn an_application_at_another_argument_is_unknown() {
  let held = vec![Predicate::compare(
    f_of("x"),
    Comparison::Above,
    Term::literal(0),
  )];
  let goal = Predicate::compare(f_of("y"), Comparison::Above, Term::literal(0));
  assert_eq!(Solver::discover().prove(&held, &goal), Verdict::Refuted);
}

#[test]
fn the_encoding_declares_each_function_once() {
  let goal = Predicate::compare(
    f_of("x").plus(&f_of("y").scaled(2)),
    Comparison::AtLeast,
    Term::application("g", Vec::new()),
  );
  let script = encode(&[], &goal);
  assert!(script.starts_with("(set-logic QF_UFLIA)"), "{script}");
  assert_eq!(
    script.matches("(declare-fun |fn f| (Int) Int)").count(),
    1,
    "{script}"
  );
  assert!(script.contains("(declare-fun |fn g| () Int)"), "{script}");
  assert!(
    script.contains("(assert (not (>= (+ (|fn f| |x|) (* 2 (|fn f| |y|))) |fn g|)))"),
    "{script}"
  );
}

fn word(name: &str) -> Bits {
  Bits::Word(name.to_string())
}

fn wrapping_add_one(name: &str) -> Bits {
  Bits::Operation {
    op: "wrapping_add".to_string(),
    left: Box::new(word(name)),
    right: Box::new(Bits::Constant(1)),
  }
}

fn bits(left: Bits, op: Comparison, right: Bits) -> Predicate {
  Predicate::Bitwise { left, op, right }
}

/// #134's third slice: over eight bits `x + 1 > x` holds exactly when
/// `x < 255`, which linear integer arithmetic cannot say.
#[test]
fn a_bit_vector_query_knows_where_a_byte_wraps() {
  let goal = bits(wrapping_add_one("x"), Comparison::Above, word("x"));
  let below = bits(word("x"), Comparison::Below, Bits::Constant(255));
  let session = || Session::open_bits(&Solver::discover());
  assert_eq!(
    session().ask(&query_bits(&[below], &goal, 8, false)),
    Verdict::Proved
  );
  assert_eq!(
    session().ask(&query_bits(&[], &goal, 8, false)),
    Verdict::Refuted
  );
}

#[test]
fn a_bit_vector_query_is_its_own_logic_at_the_operands_width() {
  let goal = bits(wrapping_add_one("x"), Comparison::Above, word("x"));
  let script = encode_bits(&[], &goal, 16, true);
  assert!(script.starts_with("(set-logic QF_BV)"), "{script}");
  assert!(
    script.contains("(declare-const |x| (_ BitVec 16))"),
    "{script}"
  );
  assert!(
    script.contains("(assert (not (bvsgt (bvadd |x| (_ bv1 16)) |x|)))"),
    "{script}"
  );
  assert!(bits_fit(&goal, 8, false));
  assert!(!bits_fit(
    &bits(word("x"), Comparison::Below, Bits::Constant(256)),
    8,
    false
  ));
}

/// An integer query never asserts a bit-vector fact: it is not in its logic.
#[test]
fn an_integer_query_leaves_a_bit_vector_hypothesis_out() {
  let held = vec![bits(word("x"), Comparison::Below, Bits::Constant(3))];
  let goal = Predicate::compare(Term::variable("x"), Comparison::Below, Term::literal(3));
  assert_eq!(Solver::discover().prove(&held, &goal), Verdict::Refuted);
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

/// Industrial/voltaic#247: a session sends every query of a build to one
/// process, each between `(push)` and `(pop)`, so one build pays Z3's startup
/// once. Against the real solver, a session gives each query the verdict a
/// process of its own would.
#[test]
fn a_session_answers_each_query_as_a_fresh_process_would() {
  let proved = Predicate::compare(Term::length_of("xs"), Comparison::Above, Term::literal(0));
  let refuted = Predicate::compare(Term::variable("i"), Comparison::Above, Term::literal(5));
  let mut session = Session::open(&Solver::discover());
  for _ in 0..3 {
    assert_eq!(session.prove(&in_bounds(), &proved), Verdict::Proved);
    assert_eq!(session.prove(&in_bounds(), &refuted), Verdict::Refuted);
  }
}

/// `counting.sh` answers `unsat` to the first `check-sat` it reads and `sat` to
/// every later one, so a third `Refuted` is only possible if all three queries
/// reached the same process. A process per query would prove all three.
#[test]
fn a_session_asks_every_query_through_one_process() {
  let solver = Solver {
    program: fixture("counting.sh"),
    timeout_ms: 50,
  };
  let goal = Predicate::always();
  let mut session = Session::open(&solver);
  assert_eq!(session.prove(&[], &goal), Verdict::Proved);
  assert_eq!(session.prove(&[], &goal), Verdict::Refuted);
  assert_eq!(session.prove(&[], &goal), Verdict::Refuted);
}

/// The timeout is still per query, not per batch: a query that hangs is
/// unanswered at its own deadline, its process is killed, and the next query
/// is asked in a fresh process rather than poisoned by the hung one.
#[test]
fn a_hung_query_is_unanswered_and_the_next_gets_a_fresh_process() {
  let solver = Solver {
    program: fixture("counting.sh"),
    timeout_ms: 50,
  };
  let goal = Predicate::always();
  let hung = at_least(Term::variable("hang"), Term::literal(0));
  let mut session = Session::open(&solver);
  assert_eq!(session.prove(&[], &goal), Verdict::Proved);
  let started = Instant::now();
  let verdict = session.prove(&[], &hung);
  assert!(matches!(verdict, Verdict::Unanswered(_)), "{verdict:?}");
  assert!(
    started.elapsed() < Duration::from_secs(10),
    "took {:?}",
    started.elapsed()
  );
  assert_eq!(session.prove(&[], &goal), Verdict::Proved);
}

/// What a session sends is the cache's key less its logic line, so batching
/// changes no remembered verdict's key.
#[test]
fn the_encoding_is_the_logic_then_the_query() {
  let goal = at_least(Term::length_of("xs"), Term::literal(0));
  assert_eq!(
    encode(&in_bounds(), &goal),
    format!("{LOGIC}{}", query(&in_bounds(), &goal))
  );
}
