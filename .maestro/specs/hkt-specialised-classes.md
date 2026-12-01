---
slug: hkt-specialised-classes
title: Specialised higher-kinded classes (Industrial/voltaic#22, milestone 1)
mode: heavy
work_type: initiative
risk_class: high
lane: heavy
plan: .maestro/missions/hkt-specialised-classes.plan.md
acceptance_criteria:
  - Charter docs amended (DECLINED.md HKT and comprehension rows, doc 86 §5.6, doc 93 §6, doc 80-86 §6) and design doc 103 + plan doc 105 approved by the owner before any code leaf is claimed.
  - "`class Monad m` whose parameter is applied in a member signature is a higher-kinded class; Lattice gives `m` kind `* -> *`, instantiates m-generic functions per call site, and rejects arity misuse, `m` in a data field and non-ground specialisation with VLT diagnostics pinned by tests/ui cases."
  - A function constrained by an HKT class emits one `__vlt_<fn>_<constructor>` Rust function per constructor used, and no HKT class, HKT instance or template function reaches the .vrs.
  - "`#[voltaic::lowering(statement)]` instances lower plain `do` to `let p = e?;` rows in the enclosing fn body (try-block closure when not at the fn tail); `#[voltaic::lowering(closure)]` instances lower to the same `.method(move |x| ...)` text `do .method` emits today."
  - Plain `do` takes its instance from the type (template parameter, enclosing return type, ascription, or Lattice's inference of the rows); an unresolved `do` is a VLT diagnostic, never a guess.
  - The g2 seed blob and the tree still agree on every ported crate and every example (`cargo nextest run -p voltaic-seed`); no new syntax appears in examples/*.vlt or crates/*/vlt; no seed refresh.
non_goals:
  - Parameter form, StateT/ReaderT/WriterT, transformer stacks (milestone 2).
  - Iterator, Future and id_effect Effect instances (milestone 2).
  - Promotion of the new surface to examples/ and goldens (generation 3).
  - Cross-file or cross-crate templates (milestone 2).
  - Any compiler-shipped instance or prelude; implicit cloning; law checking.
---

# Specialised higher-kinded classes — milestone 1

Ticket: Industrial/voltaic#22 (option C). The hierarchical plan is
`.maestro/missions/hkt-specialised-classes.plan.md`; this spec carries the
acceptance criteria and non-goals that plan is checked against.
