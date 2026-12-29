# The 4.0 rewrites, in order

`voltaic migrate` with no pass flag, on a 3.x file, runs every rewrite in `DEFAULT_PASS`,
in this order, each gated against the text before it. The order is the one
[doc 142 §3.1](<../../../docs/142 - 142 - The Turn to Voltaic 4.md#31-the-default-pass>)
fixes, and each rewrite is a page of its own under `migrate4/`, written by its ticket and
registered here by the integrator: the binding phase's `shadow_rename` and
[`reassign`](migrate4/reassign.vlt.md) (rows 1 and 2), then the token phase's `macro_call`,
`words`, `lambda`, `bang_call` and [`unit_tail`](migrate4/unit_tail.vlt.md) (rows 3 to 7),
then the three rewrites of the constructs [#536](../../../docs/CONSTRUCT_CENSUS.md)'s census
removed, [`operator`](migrate4/operator_call.vlt.md),
[`synonym`](migrate4/synonym_inlined.vlt.md) and [`over`](migrate4/over_assign.vlt.md),
which run before any respelling of names so that what they copy is still 3.x text,
then the names and declarations phase's [`dotted`](migrate4/dotted.vlt.md),
[`record`](migrate4/record.vlt.md), [`newtype`](migrate4/newtype_merged.vlt.md),
[`arrow_type`](migrate4/arrow_type.vlt.md), [`headers`](migrate4/headers.vlt.md),
[`given`](migrate4/given_retired.vlt.md), [`hatch`](migrate4/hatch.vlt.md) and
[`with`](migrate4/with_do.vlt.md) (rows 8 to 15), then the inference deletions (rows 16
to 21): [`propagate`](migrate4/propagate.vlt.md) with, at refusal,
[`propagate_default`](migrate4/propagate_default.vlt.md) right after it, [`borrow`](migrate4/borrow.vlt.md),
[`mut`](migrate4/mutable.vlt.md),
[`move`](migrate4/moving.vlt.md), [`async`](migrate4/async_inferred.vlt.md) and
[`const`](migrate4/const_inferred.vlt.md). `OUTSIDE_THE_PASS` holds the rewrites that run
only when `--only` names them: the probe the framework's own tests exercise it with;
`inner_shadow_rename`, the inner-shadow half of row 1 alone, which #511 ran over the
corpora whose field shadows are their point; and
[`continue`](migrate4/continue_guard.vlt.md), which doc 138 runs at the crossing as each
crate's second commit, gated on its tests, and [`return`](migrate4/return_tail.vlt.md),
which runs after it as a third (#526). [`page`](migrate4/page.vlt.md) is the framework
itself: the rewrite's interface, the page layer, the gate shapes and the run.

```voltaic
pub module page

module arrow_type
module bang_call
module dotted
module given_retired
module headers
module newtype_merged

pub module borrow
pub module continue_guard
pub module hatch
pub module lambda

module macro_call

pub module moving
pub module mutable
pub module operator_call
pub module over_assign

module probe
module propagate_default
module reassign

pub module async_inferred
pub module const_inferred
pub module propagate
pub module record
pub module return_tail

module shadow_rename

pub module synonym_inlined

module unit_tail

pub module with_do
pub module words

import crate.migrate4.page.Rewrite

pub DEFAULT_PASS : &[Rewrite] = &[shadow_rename.SHADOW_RENAME, reassign.REASSIGN, macro_call.MACRO_CALL, words.WORDS, lambda.LAMBDA, bang_call.BANG_CALL, unit_tail.UNIT_TAIL, operator_call.OPERATOR_CALL, synonym_inlined.SYNONYM_INLINED, over_assign.OVER_ASSIGN, dotted.DOTTED, record.RECORD, newtype_merged.NEWTYPE, arrow_type.ARROW_TYPE, headers.HEADERS, given_retired.GIVEN, hatch.HATCH, with_do.WITH_DO, propagate.PROPAGATE, propagate_default.PROPAGATE_DEFAULT, borrow.BORROW, mutable.MUT, moving.MOVE, async_inferred.ASYNC_INFERRED, const_inferred.CONST_INFERRED]
pub OUTSIDE_THE_PASS : &[Rewrite] = &[probe.PROBE_RENAME, shadow_rename.INNER_SHADOW_RENAME, continue_guard.CONTINUE_GUARD, return_tail.RETURN_TAIL]
```
