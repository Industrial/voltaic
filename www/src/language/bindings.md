# Bindings and control flow

{{#include ../../../examples/bindings.vlt.md:2:}}

*The samples on this page are still written in the 3.x spelling until the examples cross
to Voltaic 4; both spellings build in 4.0's window, and the prose gives the 4.0 one.*

## Binding, and rebinding

`x = e` reads its target by where the name is bound. Bound at the **same
depth** (the same statement list), or not bound at all, it binds a new name, a
Rust shadow, so its type may change. Bound in an **enclosing scope** (an outer
block, a loop body's parent, a closure's enclosing function) it **assigns** to
that binding, and the binding is made `let mut` for you; no `mut` is written. A
function's parameters and the binders a pattern row, a loop or a lambda
introduces are at the depth of the body they guard, so `text = text.trim!` there
rebinds. A place that is not a bare name (`p.x`, `xs[i]`, `*r`) is always an
assignment, and `_ = e` discards. A pattern that would assign some names and
bind others is `VLT0303`. The 3.x `:=` still builds in the window and is
`VLT0118` at 4.0.0.

A read-modify-write is a compound assignment, `count += 1`, for each of
`+ - * / % ^ & | << >>`; `voltaic fmt` rewrites `count = count + 1` into it.
An inner `=` that binds a new name nothing reads, within two edits of an outer
one, is the lint `VLT1008`: *"`cuont` is a new binding and is never read; did
you mean `count`?"*. `@voltaic::allow shadow` on the line above silences a
shadowing warning; the attribute is consumed by the compiler and never reaches
rustc.

## The early exit is the binding's `else` tail

There is no `guard` keyword: it is removed, and `guard e is p else` is
`VLT0118`, which names the replacement. The early-return form is a binding with
an `else` tail, shown in [A binding with an `else` tail](#a-binding-with-an-else-tail)
below. A pattern that does not match runs the tail, which must diverge, so the
happy path stays at one indentation level instead of nesting every
precondition. `voltaic migrate` respells `guard` for you.

## The guard ladder

{{#include ../../../examples/ladder.vlt.md:2:}}

A multi-branch conditional is a **guard ladder** — `| condition = value` rows
with `| _ =` as the catch-all — and it is admissible **wherever a value is**,
not only as a clause body. Nothing delimits it: the dedent ends it, which is
why a construct that needs `if`/`else`/`end` in other languages needs neither
bracket nor keyword here.

**Consecutive rows are one ladder.** Two `| condition = …` lines with nothing
between them are a single `if`/`else if` chain, so only the first row whose
condition holds runs, and `voltaic fmt` aligns them as one. That is the
intended reading, not an accident to be diagnosed: a blank line, or any other
statement, between two rows ends the first ladder and starts another, and the
two then run independently. If two guards were meant to be separate, put a
blank line between them (`crates/voltaic-cli/tests/run/ladder_adjacency.vlt.md`).

## Pattern rows

{{#include ../../../examples/rows.vlt.md:2:}}

A ladder arm may be a **pattern row** — `| held is Some _n = "some"` — which is
what an inline `case … of` was for (`case` and `of` are removed, each `VLT0118`).
Two or more rows on one scrutinee fold into a `match`. Multi-clause definitions already give you
pattern rows on a function's parameters; this is the same dispatch in the
middle of a body, where multi-clause dispatch cannot reach.

## A binding with an `else` tail

{{#include ../../../examples/else_tail.vlt.md:2:}}

`Some v = rest.pop! else break` is Rust's let-else, stated explicitly like
everything else Voltaic emits (the borrow of `rest` is inferred). The tail takes any diverging statement,
`break` or `panic "…"`. There is no `return` in Voltaic 4 (#526): an early exit is
the function's result, so `Some head = xs.first! else return None` is written
`| xs.first! is Some head =` with the rest indented beneath it, then `| _ = None`.
`voltaic migrate --only return` writes that for the common shapes.

The same tail is the loop. `for`, `while` and `until` are removed (each is
`VLT0118`): a cursor loop, `Some p = it.next! else break` as the first
statement of a `loop`, is the `for`, and the emitter folds it back into Rust's
`for`. A loop's condition is a ladder row at the top of the `loop` that
`break`s.

There is no `continue` in Voltaic 4. The rest of a loop body that should be
skipped is written **under** the condition that lets it run: `| e is Some s =`
with the rest indented beneath it, in place of `Some s = e else continue`.
`voltaic migrate --only continue` restructures the common shapes.

## `do h` runs a block under a handler

`do h`, then the code indented below it, runs that code with `h` answering
the operations of a user-declared effect. See
[Types, generics, async and traits](types.md#user-declared-effects). `with` is
retired in Voltaic 4: `with h` is `do h`, and `with v = o.map` over the rest of
a body is the lambda `o.map $ v ->` with the rest indented. The older `with`
block, which made a receiver implicit for a run of mutations, was removed in 3.0;
a member under its `data` reads and assigns its fields by name instead, as
[Functions](functions.md) shows.

## Named bind — callback flattening

{{#include ../../../examples/bind.vlt.md:2:}}

`do .method` is a block modifier, and `<-` inside it binds through the method
the modifier names — so a pyramid of callbacks becomes a sequence of steps.
This is the construct [Declined and unreachable](../reference/declined.md)
refused as a *general monadic comprehension*, reopened on the terms that
document set: the **modifier** is the type-free discrimination, so Voltaic
chooses nothing between `flat_map` and `and_then` — it transcribes the method
you named. The final row is written out for the same reason, rather than having
a `pure` inserted for you.

A plain `do`, with no method named, binds through an instance of a class over a
type constructor, and can be made **resumable**, so a running block is a value
that can be stored and stepped. Both are in
[Types, generics, async and traits](types.md#specialised-classes).

## Blocks, labels and loops

{{#include ../../../examples/local.vlt.md:2:}}

Block expressions have values. Labels name a loop or block so a `break` can
leave a specific one, carrying a value out if it has one.

## Lazy bindings

`@lazy` above a binding computes its value once, on its first use. A local
becomes a `LazyCell`, and every use reads it as the value it holds.

{{#include ../../../examples/lazy.vlt.md:2:}}

At module scope a parameterless binding marked `@lazy` becomes a `static`
holding a `LazyLock`, keeping the name its author wrote.

{{#include ../../../examples/lazy_static.vlt.md:2:}}

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 7, *Bindings and control flow*.
