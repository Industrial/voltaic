# Declined and unreachable

Two different lists, and the difference matters.

**Unreachable** means Voltaic has no surface for a Rust construct. One is left,
defining a macro, with a fixture the gate asserts still fails: see
[Rust reachability](../language/reachability.md).

**Declined** means Voltaic will not grow the construct. Those are decisions,
recorded with reasoning, in `docs/DECLINED.md`.

## What is declined, and why

| Declined | Reasoning |
|---|---|
| Default arguments | Labelled arguments already cover the readable cases; defaults add an invisible second signature |
| `...` rest patterns | Field punning and `..` cover the uses; the spelling collided with range syntax. `...base` at the end of a *construction* is the record spread (#515), not a pattern |
| Optional chaining (`?.`) | Shipped, then retired by plan 57 — it overlapped `??` (itself removed in 3.0) and the receiver-last method call |
| The panic family | Shipped, then retired by plan 64 |
| `voltaic lean` and the Lean proofs | Shipped in 2.0, removed in 3.0: the model was generated, but every theorem about it had to be stated and proved by hand |
| Implicit cloning | When no assignment of modes satisfies every use the answer is a diagnostic, never a clone; `x@clone` is how you ask for one |
| Converting a string literal to `String` | A plain literal is a `&str`; write `.to_string!` or interpolate |
| A borrow checker | Rust has one. Two checkers means two that can disagree |
| An exhaustiveness checker | As above |
| Deciding whether a program is well-typed | As above. Voltaic infers types to write them into the generated Rust; rustc is the one that accepts or rejects |
| A standard library | crates.io is the standard library. No plan implements a library function |

## The one that is worth dwelling on

**No standard library** is the rule with the largest measured payoff. A
predecessor project spent 112 of its 203 units of work building one. That is
the cost this rule avoids, and it is why "which crate should I use" is always
the right question here and "does Voltaic have a built-in for this" never is.

## Retired rather than declined

Three things — optional chaining, the panic family and `voltaic lean` — were
built, shipped, and then removed. They are listed with the declines because the outcome is the
same for you as a user, but the distinction is recorded in the project's own
documents: a decline is a decision made in advance, and a retirement is a
decision corrected afterwards. Both are kept, because a document that only
shows the decisions that worked is a document that teaches nothing.
