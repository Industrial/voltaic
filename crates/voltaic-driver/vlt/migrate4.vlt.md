# The 4.0 rewrites, in order

`voltaic migrate` with no pass flag, on a 3.x file, runs every rewrite in `DEFAULT_PASS`,
in this order, each gated against the text before it. The order is the one
[doc 142 §3.1](<../../../docs/142 - 142 - The Turn to Voltaic 4.md#31-the-default-pass>)
fixes, and each rewrite is a page of its own under `migrate4/`, written by its ticket and
registered here by the integrator: the binding phase's `shadow_rename` (row 1), then the
token phase's `macro_call`, `words`, `lambda`, `bang_call` and
[`unit_tail`](migrate4/unit_tail.vlt.md) (rows 3 to 7), then the names phase's
[`dotted`](migrate4/dotted.vlt.md) and [`record`](migrate4/record.vlt.md) (rows 8 and 9),
then the inference deletions (rows 16 to 21): [`propagate`](migrate4/propagate.vlt.md),
[`borrow`](migrate4/borrow.vlt.md), [`mut`](migrate4/mutable.vlt.md),
[`move`](migrate4/moving.vlt.md), [`async`](migrate4/async_inferred.vlt.md) and
[`const`](migrate4/const_inferred.vlt.md). `OUTSIDE_THE_PASS` holds the rewrites that run
only when `--only` names them: today only the probe the framework's own tests exercise it
with. [`page`](migrate4/page.vlt.md) is the
framework itself: the rewrite's interface, the page layer, the gate shapes and the run.

```voltaic
pub module page

module bang_call
module dotted

pub module borrow
pub module lambda

module macro_call

pub module moving
pub module mutable

module probe

pub module async_inferred
pub module const_inferred
pub module propagate
pub module record

module shadow_rename
module unit_tail

pub module words

import crate::migrate4::page::Rewrite

pub const DEFAULT_PASS : &[Rewrite] = &[shadow_rename::SHADOW_RENAME, macro_call::MACRO_CALL, words::WORDS, lambda::LAMBDA, bang_call::BANG_CALL, unit_tail::UNIT_TAIL, dotted::DOTTED, record::RECORD, propagate::PROPAGATE, borrow::BORROW, mutable::MUT, moving::MOVE, async_inferred::ASYNC_INFERRED, const_inferred::CONST_INFERRED]
pub const OUTSIDE_THE_PASS : &[Rewrite] = &[probe::PROBE_RENAME]
```
