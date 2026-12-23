//! Plan 44 leaf 1: doc 03's zero-cost claim, asserted exactly.
//!
//! For every pair under `benchmarks/pairs/`, the generated Rust and the
//! hand-written Rust compile to **identical optimised LLVM IR**.
//!
//! # Why this is not a timing comparison
//!
//! Doc 04's row 44 asks for *"within noise"*, and §1.2 declines it for the
//! gate. A timing assertion is a flaky gate: plan 23 §10.8, doc 30 §8.7 and
//! plan 43 §10.3 are three rows that wrote *unexplained* into their results
//! because a gate failed for a load-dependent reason, and this repository's
//! blaze targets have been SIGKILLed by memory pressure from outside it.
//!
//! Identical IR is deterministic, exact and actionable: *within noise* becomes
//! *identical*, which is the claim doc 03 makes, and a failure is a diff
//! saying **what was added** rather than a number saying *slower*.
//!
//! # The negative case is the point of `unequal`
//!
//! A comparison that passes on every pair cannot distinguish *the lowering is
//! free* from *the comparison is vacuous*. `unequal.rs` clones where its
//! `.vlt` does not, and `the_comparison_can_fail` asserts the IR **differs**.
//!
//! That is not a hypothetical worry. `unequal` was the pair that exposed it:
//! its function was named after neither half's convention, so the comparison
//! looked for a symbol that was not there and found an empty body — which
//! passes an equality assertion for the worst possible reason.

use std::path::{Path, PathBuf};
use voltaic_bench::{Pair, function_asm, function_ir, module_ir, pairs, rustc_path};

fn root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn scratch() -> PathBuf {
  root().join(".tmp/zero-cost")
}

/// The pair whose two sides are deliberately not equivalent.
const NEGATIVE: &str = "unequal";

/// Pairs that measure a lowering's cost rather than gate that it is free.
///
/// `closure_chain` is #51's wave 1: a `closure` instance over a boxed-future
/// `Task` against the same `do` written as one `async` block, and
/// `the_closure_chain_is_not_one_state_machine` asserts the two differ. It is
/// also the negative case for the whole-module comparison below, as `unequal`
/// is for the per-function one. Doc 103 §6.8 has the numbers.
const MEASURED: &[&str] = &["closure_chain"];

/// Pairs compared over the whole optimised module as well as the target
/// function.
///
/// `fused_do` is #51's wave 2, the `lift` form of `closure_chain`'s `do`.
/// What a closure chain costs is made inside `poll` functions reached through
/// a vtable, which the target never inlines, so a per-function comparison
/// alone would not see it come back.
const WHOLE_MODULE: &[&str] = &["fused_do"];

/// Pairs that measure the `resumable` lowering against the closure lowering.
///
/// `resumable_do` is #54's benchmark leaf: a `do` lowered to a state enum and
/// a `step`, against the same block as a chain of boxed closures, which is
/// what holding a block between two binds costs without the enum.
/// `the_resumable_step_allocates_nothing` asserts the direction, and doc 125
/// §6 has the numbers.
const STEPPED: &[&str] = &["resumable_do"];

/// Transpile a pair's `.vlt` to Rust.
///
/// The same steps as `voltaic build` — parse, `analyse_at`, refuse on an open
/// row, emit under the analysis's method scope — but linked rather than run
/// through the `voltaic` binary, so a failure is a diagnostic here instead of
/// an exit code, and so the test does not depend on a build having happened.
///
/// It once stopped at parse and emit, which was the same output for every pair
/// that needed no analysis and a panic for the first one that did: a template
/// and its `do` are resolved by the driver's `specialise` pass, inside
/// `analyse_at`, and reach the emitter unresolved without it.
fn generated(pair: &Pair) -> String {
  let text = std::fs::read_to_string(&pair.vlt)
    .unwrap_or_else(|e| panic!("should read {}: {e}", pair.vlt.display()));
  let source = voltaic_driver::voltaic_text(&pair.vlt, text);
  let mut program = voltaic_parser::parse_source(&source)
    .unwrap_or_else(|e| panic!("{} should parse: {e:?}", pair.vlt.display()));
  let analysis = voltaic_driver::analyse_at(&mut program, &pair.vlt);
  assert!(
    analysis.open.is_empty(),
    "{} should analyse with nothing open, as `voltaic build` requires: {:?}",
    pair.vlt.display(),
    analysis.open
  );
  let scope = voltaic_emit::MethodScope::enter(voltaic_emit::MethodTable::from_spans(
    analysis.methods.as_slice(),
  ));
  let emitted = voltaic_emit::emit(&program);
  drop(scope);
  emitted
}

fn hand_written(pair: &Pair) -> String {
  std::fs::read_to_string(&pair.rust)
    .unwrap_or_else(|e| panic!("should read {}: {e}", pair.rust.display()))
}

/// The emitted Rust with every item made `pub`, so `--crate-type=lib` keeps
/// it.
///
/// Voltaic emits a private `fn` for an unexported declaration, and a private
/// function in a library is dead code that rustc optimises away — which would
/// make every comparison trivially equal, and equal for the one reason that
/// means nothing. The hand-written halves are already `pub`; this is the
/// generated half catching up.
///
/// A rewrite of the *input to rustc*, not of the emitter's output as a
/// product: the visibility is irrelevant to the claim and necessary to measure
/// it.
///
/// A struct's fields need `pub` too, or the hand-written half's `inner.x` has
/// nothing to read. Only the lines between a top-level `struct … {` and its
/// closing `}` are fields: a struct *literal* inside a function body has the
/// same `name: value,` shape, and `specialised_closure` writes one in a
/// `match` arm and in a closure, where a `pub` would not compile.
fn as_library(rust: &str) -> String {
  let mut in_struct = false;
  rust
    .lines()
    .map(|line| {
      if line.starts_with("fn ") || line.starts_with("struct ") {
        in_struct = line.starts_with("struct ") && line.trim_end().ends_with('{');
        format!("pub {line}")
      } else if in_struct && line == "}" {
        in_struct = false;
        line.to_string()
      } else if in_struct && line.starts_with("    ") {
        format!("    pub {}", line.trim_start())
      } else {
        line.to_string()
      }
    })
    .collect::<Vec<_>>()
    .join("\n")
}

/// Criterion 1: the corpus exists and every pair has both halves.
#[test]
fn every_pair_has_both_halves() {
  let found = pairs(&root());
  assert!(
    found.len() >= 6,
    "plan 44 §1.3 names seven lowerings; found {} pairs",
    found.len()
  );
  for pair in &found {
    assert!(pair.vlt.is_file(), "{} is missing", pair.vlt.display());
    assert!(pair.rust.is_file(), "{} is missing", pair.rust.display());
  }
  assert!(
    found.iter().any(|pair| pair.stem == NEGATIVE),
    "the negative case {NEGATIVE} should be in the corpus"
  );
}

/// Criterion 2: both halves of a pair define the **same** function.
///
/// The comparison reads a `define` block by name, so a pair whose two files
/// named their function differently would look for a symbol that is not there,
/// find an empty body, and pass every equality assertion vacuously.
///
/// The name is discovered from the hand-written half rather than derived from
/// the filename — `catch` and `guard` are keywords, so no function can be
/// called either — and this is the check that the `.vlt` agrees.
///
/// The marker is `:` as of plan 52. This assertion was the last thing in the
/// repository still spelling it `::`, and it survived a repository-wide sweep
/// because the `::` is a literal inside a `format!` template: the space before
/// it comes from `"{} ::"`, so a grep for a spaced `::` in source files does
/// not match the line that produces one.
#[test]
fn both_halves_define_the_same_function() {
  let found = pairs(&root());
  assert!(!found.is_empty(), "the corpus should not be empty");
  for pair in found {
    let vlt = std::fs::read_to_string(&pair.vlt).expect("should read");
    assert!(
      vlt.contains(&format!("{} :", pair.function)),
      "{} should declare `{} :`, which is what {} defines",
      pair.vlt.display(),
      pair.function,
      pair.rust.display()
    );
  }
}

/// Criteria 3 and 5: identical optimised IR, for every equivalent pair.
///
/// Deterministic by construction — the same bytes every run — so this belongs
/// in the gate rather than in a report.
#[test]
fn the_lowerings_are_free() {
  assert!(
    rustc_path().is_some(),
    "no rustc answered `--version` like rustc; plan 44 §1.1 expects one, and \
     AGENTS.md records why neither PATH nor RUSTC can be trusted here"
  );

  let mut checked = 0;
  for pair in pairs(&root()) {
    if pair.stem == NEGATIVE
      || MEASURED.contains(&pair.stem.as_str())
      || STEPPED.contains(&pair.stem.as_str())
    {
      continue;
    }
    let generated_ir = function_ir(&as_library(&generated(&pair)), &pair.function, &scratch())
      .unwrap_or_else(|| {
        panic!(
          "the Rust generated from {} did not compile under -O",
          pair.vlt.display()
        )
      });
    let hand_ir = function_ir(&hand_written(&pair), &pair.function, &scratch())
      .unwrap_or_else(|| panic!("{} did not compile under -O", pair.rust.display()));

    assert!(
      !generated_ir.is_empty(),
      "`{}`'s comparison found no body for `{}`, which would pass equality \
       for the one reason that means nothing",
      pair.stem,
      pair.function
    );
    assert_eq!(
      generated_ir, hand_ir,
      "`{}` is not zero-cost: the generated Rust and the hand-written Rust \
       compile to different IR.\n\n--- generated\n{generated_ir}\n--- hand-written\n{hand_ir}",
      pair.stem
    );
    if WHOLE_MODULE.contains(&pair.stem.as_str()) {
      let generated_module = module_ir(&as_library(&generated(&pair)), &pair.function, &scratch())
        .expect("the generated side should compile");
      let hand_module = module_ir(&hand_written(&pair), &pair.function, &scratch())
        .expect("the hand side should compile");
      assert_eq!(
        generated_module, hand_module,
        "`{}` is not zero-cost over the whole module, though its target function \
         is.\n\n--- generated\n{generated_module}\n--- hand-written\n{hand_module}",
        pair.stem
      );
    }
    checked += 1;
  }
  assert!(
    checked >= 5,
    "only {checked} pairs were compared, which is too few to mean anything"
  );
}

/// Criterion 4: the comparison can fail.
///
/// Without this, `the_lowerings_are_free` proves only that it found nothing —
/// the same output whether the lowerings are free or the harness is comparing
/// empty strings.
#[test]
fn the_comparison_can_fail() {
  assert!(rustc_path().is_some(), "no verified rustc");
  let pair = pairs(&root())
    .into_iter()
    .find(|pair| pair.stem == NEGATIVE)
    .expect("the negative pair should exist");

  let generated_ir = function_ir(&as_library(&generated(&pair)), &pair.function, &scratch())
    .expect("the generated side should compile");
  let hand_ir = function_ir(&hand_written(&pair), &pair.function, &scratch())
    .expect("the hand side should compile");

  assert!(
    !generated_ir.is_empty(),
    "the comparison reads a function body, and this one is empty — which \
     would make every other assertion vacuous"
  );
  assert_ne!(
    generated_ir, hand_ir,
    "`{NEGATIVE}`'s two sides are deliberately not equivalent, so their IR \
     must differ — if it does not, the comparison is not comparing anything"
  );
}

/// #51 wave 1: a `do` at a `closure` instance over an effect built from a
/// future is **not** the hand-written `async` block, at `-O`.
///
/// The comparison is over the whole module, not the target function. Each
/// bind's continuation runs inside a boxed future's `poll`, reached through a
/// vtable, so the allocations a closure chain adds sit in functions the
/// target never inlines. `pair_sum`'s own body differs only in the size of
/// the first state machine (72 bytes against 56) and calls the allocator the
/// same four times either way; a per-function comparison sees that a cost
/// exists, and not where it is.
///
/// What is asserted is the direction, not the numbers: the closure chain
/// defines more functions and calls the allocator from more places. The
/// counts are recorded in doc 103 §6.8, and a change to rustc may move them.
#[test]
fn the_closure_chain_is_not_one_state_machine() {
  assert!(rustc_path().is_some(), "no verified rustc");
  for stem in MEASURED {
    let pair = pairs(&root())
      .into_iter()
      .find(|pair| pair.stem == *stem)
      .unwrap_or_else(|| panic!("the measured pair {stem} should exist"));

    let generated_ir = module_ir(&as_library(&generated(&pair)), &pair.function, &scratch())
      .unwrap_or_else(|| {
        panic!(
          "the Rust generated from {} did not compile under -O",
          pair.vlt.display()
        )
      });
    let hand_ir = module_ir(&hand_written(&pair), &pair.function, &scratch())
      .unwrap_or_else(|| panic!("{} did not compile under -O", pair.rust.display()));

    let defines = |ir: &str| ir.lines().filter(|l| l.starts_with("define ")).count();
    let allocations = |ir: &str| ir.matches("___rust_alloc(").count();

    assert!(
      defines(&hand_ir) > 1 && allocations(&hand_ir) > 0,
      "`{stem}`'s hand-written module should define its state machine and \
       allocate its boxes; found {} functions and {} allocation sites:\n{hand_ir}",
      defines(&hand_ir),
      allocations(&hand_ir)
    );
    assert!(
      defines(&generated_ir) > defines(&hand_ir)
        && allocations(&generated_ir) > allocations(&hand_ir),
      "`{stem}`'s closure chain should cost more than one `async` block: \
       generated {} functions and {} allocation sites, hand-written {} and {}. \
       If they are now equal, #51's measurement has flipped and doc 103 §6.8 \
       is out of date",
      defines(&generated_ir),
      allocations(&generated_ir),
      defines(&hand_ir),
      allocations(&hand_ir)
    );
  }
}

/// #54's benchmark leaf: a resumable `do`, driven to its end, against the same
/// block as a chain of boxed closures.
///
/// The two are not equivalent programs and are not claimed to be. A closure
/// that is to be held between two binds has to be boxed, so the closure side
/// allocates once per bind and runs each continuation through a vtable; the
/// state enum is a value on the stack and `step` is one `match`. What is
/// asserted is the direction, over the whole optimised module: the resumable
/// side never calls the allocator and makes no indirect call, and the closure
/// side does both. The counts are printed, and recorded in doc 125 §6.
#[test]
fn the_resumable_step_allocates_nothing() {
  assert!(rustc_path().is_some(), "no verified rustc");
  for stem in STEPPED {
    let pair = pairs(&root())
      .into_iter()
      .find(|pair| pair.stem == *stem)
      .unwrap_or_else(|| panic!("the stepped pair {stem} should exist"));

    let generated_ir = module_ir(&as_library(&generated(&pair)), &pair.function, &scratch())
      .unwrap_or_else(|| {
        panic!(
          "the Rust generated from {} did not compile under -O",
          pair.vlt.display()
        )
      });
    let hand_ir = module_ir(&hand_written(&pair), &pair.function, &scratch())
      .unwrap_or_else(|| panic!("{} did not compile under -O", pair.rust.display()));

    let defines = |ir: &str| ir.lines().filter(|l| l.starts_with("define ")).count();
    let allocations = |ir: &str| ir.matches("___rust_alloc(").count();
    let indirect = |ir: &str| {
      ir.lines()
        .filter(|l| l.contains("call ") && !l.contains(" @"))
        .count()
    };
    let lines = |ir: &str| ir.lines().count();

    eprintln!(
      "{stem}: resumable {} functions, {} allocation sites, {} indirect calls, {} lines of IR; \
       closures {} functions, {} allocation sites, {} indirect calls, {} lines of IR",
      defines(&generated_ir),
      allocations(&generated_ir),
      indirect(&generated_ir),
      lines(&generated_ir),
      defines(&hand_ir),
      allocations(&hand_ir),
      indirect(&hand_ir),
      lines(&hand_ir)
    );

    assert!(
      defines(&generated_ir) > 0,
      "`{stem}`'s generated module defines nothing, which would pass every \
       count below for the one reason that means nothing:\n{generated_ir}"
    );
    assert_eq!(
      (allocations(&generated_ir), indirect(&generated_ir)),
      (0, 0),
      "`{stem}`'s state enum should be stepped with no allocation and no \
       indirect call:\n{generated_ir}"
    );
    assert!(
      allocations(&hand_ir) > 0 && indirect(&hand_ir) > 0,
      "`{stem}`'s closure side should box its continuations and call them \
       through a vtable; found {} allocation sites and {} indirect calls. If \
       rustc now removes them, doc 125 §6 is out of date:\n{hand_ir}",
      allocations(&hand_ir),
      indirect(&hand_ir)
    );
  }
}

/// A pair's **flat twin**: the same function written as a Rust author would
/// write it with no helper at all, under `benchmarks/flat/<stem>.rs`.
///
/// `the_lowerings_are_free` compares against the hand-written equivalent of
/// what the specialiser generates, so it gates that the class, instance,
/// template and `do` add nothing over that helper. Against the flat twin the IR
/// differs by inlining residue (alias-scope metadata, `.i` labels) that never
/// reaches the machine, so the claim against the flat twin is made one level
/// down: the optimised machine code of the function.
fn flat_twin(pair: &Pair) -> Option<PathBuf> {
  let path = root()
    .join("benchmarks/flat")
    .join(format!("{}.rs", pair.stem));
  path.is_file().then_some(path)
}

/// Doc 103 §10.2, measured once by hand at 0.4.0 and gated here since #84:
/// every pair with a flat twin compiles, under `-O`, to the **same machine
/// code** as that twin, line for line after directives, comments and local
/// label numbers are dropped.
///
/// Deterministic for the same reason the IR comparison is: both halves go
/// through the same rustc, with the same flags, for the same target, in the
/// same run. What it does not claim is that the listing is the same on every
/// target, only that the two halves agree on the one they were built for.
///
/// `specialised_option` has no flat twin, and that is a finding rather than an
/// omission: against `let a = x?; let b = y?; Some((a, b))` its x86-64 code
/// differs in one instruction's operand order (`testl %esi, %ecx` against
/// `testl %ecx, %esi`), which is the same instruction semantically and not
/// the same bytes. A gate that admitted it would have to normalise commutative
/// operands, which is a weaker claim than *identical*.
#[test]
fn the_specialised_copies_are_flat_machine_code() {
  assert!(rustc_path().is_some(), "no verified rustc");

  let found = pairs(&root());
  let flat_dir = root().join("benchmarks/flat");
  for entry in std::fs::read_dir(&flat_dir).expect("benchmarks/flat should exist") {
    let path = entry.expect("should list").path();
    let stem = path
      .file_stem()
      .and_then(|s| s.to_str())
      .unwrap_or_default()
      .to_string();
    assert!(
      found.iter().any(|pair| pair.stem == stem),
      "{} is a flat twin of no pair under benchmarks/pairs/",
      path.display()
    );
  }

  let mut checked = 0;
  for pair in &found {
    let Some(twin) = flat_twin(pair) else {
      continue;
    };
    let flat = std::fs::read_to_string(&twin)
      .unwrap_or_else(|e| panic!("should read {}: {e}", twin.display()));
    let generated_asm = function_asm(&as_library(&generated(pair)), &pair.function, &scratch())
      .unwrap_or_else(|| {
        panic!(
          "the Rust generated from {} did not compile under -O",
          pair.vlt.display()
        )
      });
    let flat_asm = function_asm(&flat, &pair.function, &scratch())
      .unwrap_or_else(|| panic!("{} did not compile under -O", twin.display()));

    assert!(
      generated_asm.lines().count() > 3,
      "`{}`'s listing for `{}` is nearly empty, which would pass equality for \
       the one reason that means nothing:\n{generated_asm}",
      pair.stem,
      pair.function
    );
    assert_eq!(
      generated_asm,
      flat_asm,
      "`{}` does not compile to the machine code of its flat twin {}.\n\n--- \
       generated\n{generated_asm}\n--- flat\n{flat_asm}",
      pair.stem,
      twin.display()
    );
    checked += 1;
  }
  assert!(
    checked >= 2,
    "only {checked} pairs have a flat twin; `specialised_try` and \
     `specialised_closure` should both be gated"
  );
}

/// The machine-code comparison can fail too, on the same negative pair.
#[test]
fn the_machine_code_comparison_can_fail() {
  assert!(rustc_path().is_some(), "no verified rustc");
  let pair = pairs(&root())
    .into_iter()
    .find(|pair| pair.stem == NEGATIVE)
    .expect("the negative pair should exist");

  let generated_asm = function_asm(&as_library(&generated(&pair)), &pair.function, &scratch())
    .expect("the generated side should compile");
  let hand_asm = function_asm(&hand_written(&pair), &pair.function, &scratch())
    .expect("the hand side should compile");

  assert!(
    !generated_asm.is_empty(),
    "the comparison reads a function's listing, and this one is empty"
  );
  assert_ne!(
    generated_asm, hand_asm,
    "`{NEGATIVE}`'s two sides are deliberately not equivalent, so their \
     machine code must differ"
  );
}
