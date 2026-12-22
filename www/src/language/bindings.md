# Bindings and control flow

```voltaic
{{#include ../../../examples/bindings.vlt}}
```

## Binding, and rebinding

`x = e` binds. `x := e` reassigns, and requires `mut` on the original binding.
A read-modify-write is a compound assignment, `count += 1`, for each of
`+ - * / % ^ & | << >>`; `voltaic fmt` rewrites `count := count + 1` into it.
Shadowing a name with `=` is a warning (`VLT1003`), suppressed with
`@voltaic::allow shadow` on the line above — the attribute is consumed by
the compiler and never reaches rustc.

## The early exit is the binding's `else` tail

There is no `guard` keyword: it is removed, and `guard e is p else` is
`VLT0118`, which names the replacement. The early-return form is a binding with
an `else` tail, shown in [A binding with an `else` tail](#a-binding-with-an-else-tail)
below. A pattern that does not match runs the tail, which must diverge, so the
happy path stays at one indentation level instead of nesting every
precondition. `voltaic migrate` respells `guard` for you.

## The guard ladder

```voltaic
{{#include ../../../examples/ladder.vlt}}
```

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
blank line between them (`crates/voltaic-cli/tests/run/ladder_adjacency.vlt`).

## Pattern rows

```voltaic
{{#include ../../../examples/rows.vlt}}
```

A ladder arm may be a **pattern row** — `| held is Some _n = "some"` — which is
what an inline `case … of` was for (`case` and `of` are removed, each `VLT0118`).
Two or more rows on one scrutinee fold into a `match`. Multi-clause definitions already give you
pattern rows on a function's parameters; this is the same dispatch in the
middle of a body, where multi-clause dispatch cannot reach.

## A binding with an `else` tail

```voltaic
{{#include ../../../examples/else_tail.vlt}}
```

`Some v = .pop (&mut rest) else break` is Rust's let-else, stated explicitly
like everything else Voltaic emits. The tail takes any diverging statement, and
`return` is the one that makes this the form for an early exit:
`Some head = .first xs else return None`.

The same tail is the loop. `for`, `while` and `until` are removed (each is
`VLT0118`): a cursor loop, `Some p = it.next () else break` as the first
statement of a `loop`, is the `for`, and the emitter folds it back into Rust's
`for`. A loop's condition is a ladder row at the top of the `loop` that
`break`s.

## `with` runs a block under a handler

`with h`, then the code indented below it, runs that code with `h` answering
the operations of a user-declared effect. See
[Types, generics, async and traits](types.md#user-declared-effects). The older
`with` block, which made a receiver implicit for a run of mutations, is
**removed**; a member under its `data` reads and assigns its fields by name
instead, as [Functions](functions.md) shows.

## Named bind — callback flattening

```voltaic
{{#include ../../../examples/bind.vlt}}
```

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

```voltaic
{{#include ../../../examples/local.vlt}}
```

Block expressions have values. Labels name a loop or block so a `break` can
leave a specific one, carrying a value out if it has one.

## Lazy bindings

`@lazy` above a binding computes its value once, on its first use. A local
becomes a `LazyCell`, and every use reads it as the value it holds.

```voltaic
{{#include ../../../examples/lazy.vlt}}
```

At module scope a parameterless binding marked `@lazy` becomes a `static`
holding a `LazyLock`, keeping the name its author wrote.

```voltaic
{{#include ../../../examples/lazy_static.vlt}}
```

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 7, *Bindings and control flow*.
