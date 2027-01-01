# Lattice, the inference engine

`voltaic-lattice` computes what the emitter writes down: the type of every definition
and expression, each function's effect row, each parameter's mode, the error unions a
function raises, and the refinement obligations the solver discharges. It is not a type
checker. rustc checks the emitted Rust, and a program Lattice accepts that rustc rejects
is a Lattice bug ([doc 86 §3](<../../../docs/86 - Voltaic 2.md#3-the-judgement>)). The
crate's design, one store and one solve loop for every engine, is
[doc 92 §1.1](<../../../docs/92 - 94 - The Lattice Crate.md#11-one-crate-four-engines-one-solve-loop>).

A build runs in this order:

- [`declarations`](declarations.vlt.md) reads what the program and its dependencies
  declare, and [`annotation`](annotation.vlt.md) reads written types into
  [`ty`](ty.vlt.md)'s `Ty`.
- [`generate`](generate.vlt.md) and [`generate_nested`](generate_nested.vlt.md) walk
  every definition and put a [`constraint`](constraint.vlt.md) in the
  [`store`](store.vlt.md) for each thing the code requires, each with its
  [`provenance`](provenance.vlt.md) and [`reason`](reason.vlt.md), using the names in
  [`scope`](scope.vlt.md), the [`variant`](variant.vlt.md) constructors, the
  [`prelude`](prelude.vlt.md), [`collection`](collection.vlt.md) and
  [`typed_macro`](typed_macro.vlt.md) literals, [`measure`](measure.vlt.md) units and
  [`broadcast`](broadcast.vlt.md) operators.
- [`driver`](driver.vlt.md) solves the store to a fixed point by
  [`unify`](unify.vlt.md) into a [`substitution`](substitution.vlt.md), generalising and
  instantiating [`scheme`](scheme.vlt.md)s at [`instantiation`](instantiation.vlt.md)
  sites, with [`kind`](kind.vlt.md)s checked and [`undecided`](undecided.vlt.md)
  positions left for the user. [`inline`](inline.vlt.md) solves inline modules the same
  way.
- Effects: [`infer_row`](infer_row.vlt.md) computes each function's
  [`row`](row.vlt.md) of [`effect`](effect.vlt.md)s and
  [`effect_variable`](effect_variable.vlt.md)s, [`raise`](raise.vlt.md) carries rows and
  receiver modes across calls, [`discharge`](discharge.vlt.md) lowers a handled effect,
  [`error_union`](error_union.vlt.md) builds the error type a function raises,
  [`capability`](capability.vlt.md) handles user-declared effects and
  [`termination`](termination.vlt.md) finds recursion with no witness that it ends.
- Modes: [`infer_mode`](infer_mode.vlt.md) reads each parameter's
  [`mode`](mode.vlt.md) from the body, [`std_receiver`](std_receiver.vlt.md) knows the
  `std` methods that need a unique receiver, and [`conflict`](conflict.vlt.md) reports a
  written pin below what the body needs.
- Refinements: [`fragment`](fragment.vlt.md) reads a condition into a
  [`predicate`](predicate.vlt.md) or refuses it, [`contract`](contract.vlt.md),
  [`ranged`](ranged.vlt.md) and [`promise`](promise.vlt.md) read refined types, ranged
  integers and postconditions, [`hypothesis`](hypothesis.vlt.md) gathers what is known
  at a point, and [`solver`](solver.vlt.md) asks Z3.
- [`interface_version`](interface_version.vlt.md) reads an interface file's version and
  the kinds of line voltaic 4 added.
- [`sidecar`](sidecar.vlt.md) writes the result as the `.vlt.sig` the compiler and its
  dependants read, [`explain`](explain.vlt.md) prints why a type is what it is, and
  [`query`](query.vlt.md) answers the editor's questions about one point.

The crate root re-exports what the compiler, the language server and the tests call.

```voltaic
module annotation
module broadcast
module capability
module collection
module conflict
module constraint
module contract
module declarations
module discharge
module driver
module effect
module effect_variable
module error_union
module fragment
module explain
module generate
module generate_nested
module hypothesis
module infer_mode
module infer_row
module inline
module instantiation
module kind
module measure
module mode
module prelude
module predicate
module promise
module provenance
module query
module ranged
module raise
module reason
module row
module scheme
module scope
module solver
module interface_version
module sidecar
module std_receiver
module store
module substitution
module termination
module typed_macro
module ty
module undecided
module unify
module variable
module variant

pub import annotation.{from_text, from_text_under, has_wildcard, holed_signature, impl_bound, read, read_under, type_variables, with_owner, write_type}
pub import broadcast.{Broadcast, BroadcastShape}
pub import capability.{Capabilities, Handler, Operation, Reach, capabilities}
pub import conflict.{ModeConflict, mode_conflicts}
pub import constraint.{Constraint, Obligation}
pub import contract.{Checked, Equation, Measure, Problem, SUBJECT, Schema, checked_types, measures, schema_of}
pub import declarations.{Alias, Declarations, Member, MemberKind, Requirement, collect, collect_with}
pub import discharge.{Discharge, Lowering}
pub import driver.{Failure, MAX_ROUNDS, Outcome, arrow_of, owner_of, receiver_owner, receivers, solve, solve_with}
pub import effect.{ALPHABET, Effect}
pub import effect_variable.EffectVariable
pub import error_union.{ErrorUnion, error_unions, open_error, union_name, variant_name}
pub import explain.{Step, contradicted, explain, rendered, steps, summarise}
pub import fragment.read as read_predicate
pub import fragment.{RULE_ARITY, RULE_CALL, RULE_DIVISION, RULE_IMPURE, RULE_MIXED, RULE_PRODUCT, RULE_SHAPE, Refusal, bits_of, literal_of, term_of}
pub import generate.{Inferred, Report, walk, walk_deep, walk_with}
pub import hypothesis.{admitted, hypotheses, hypotheses_checked, hypotheses_known, is_constructor, kinds_at, ranges_at, steady_names}
pub import infer_mode.{Demand, Mutation, Touch, demands_in, demands_of, mode_of, mutations_in, mutations_of}
pub import infer_row.{IO_PATHS, awaited, block_row, block_row_with, call_row, clause_row, clause_row_with, escape_row_with, expr_row, expr_row_with, fail_of, io_imports, io_path, parallel_body_row, tried_row}
pub import instantiation.{Instantiation, Use}
pub import interface_version.{Assessment, Fact, InterfaceVersion, assess, fact_line, interface_version, recognised, unknown_kinds}
pub import kind.check as check_kinds
pub import kind.{KindError, KindFault, class_arity, constructor_variables, is_higher_kinded, wrapped_parameters}
pub import mode.Mode
pub import predicate.{Application, Bits, Comparison, Fit, LEN, Predicate, Term, integer_kind}
pub import prelude.WRITTEN as PROPAGATED
pub import prelude.{PropagationReading, legacy_reading, propagates}
pub import promise.{Ensured, Promise, RESULT, Stated, checks_at_run_time, ensured_in, ensured_published, is_checked, mention_root, parameter_at, promise_of, read_linear, stated_contracts}
pub import provenance.Provenance
pub import query.{Local, Named, Query, Site, Typing}
pub import raise.{parameters_of, row_scope}
pub import ranged.{Ranged, RangedLiteral, ranged_literals, ranged_type, ranged_types}
pub import reason.Reason
pub import row.Row
pub import scheme.{INTO_ITER, POINTEE, PROJECTION, Scheme, generalise, instantiate, instantiate_with}
pub import sidecar.{Change, EDITION, HEADER, INTERFACE_MAJOR, INTERFACE_MINOR, Judgement, LEGACY_HEADER, Published, Refines, Sidecar, Unwritten, VariantRow, annotated, breaking, compare, judgement_as, judgement_of, narrows, of_report, read_sidecar, render_body, render_hashes, render_sidecar, shown_binder, signature_of, unwritten}
pub import solver.{DEFAULT_SOLVER, GRACE_MS, LOGIC, LOGIC_BITS, SOLVER_VARIABLE, Session, Solver, TIMEOUT_MS, Verdict, bits_fit, encode, encode_bits, query, query_bits}
pub import std_receiver.{ITERATOR_WITNESS, PEEKABLE, takes_unique, takes_unique_by}
pub import store.Store
pub import substitution.Substitution
pub import termination.{Cause, Witness, recurses, unbounded, witnesses, witnesses_with}
pub import ty.{ARROW, TUPLE, Ty, congruent}
pub import undecided.{UNDECIDED, Undecided, blanks, marked}
pub import unify.{Mismatch, unify, unify_all}
pub import variable.Variable
```
