# Rust reachability

What a Voltaic program can express, stated as a map rather than a promise.

{{#include ../../../examples/reachability.vlt.md:2:}}

That file is the map, it is in CI, and it is the honest answer.

## Macro definitions have no surface

Raw borrows, `as` casts, `ref` and `ref mut`, and `|` or-patterns used to
be on this list; each has a surface in 3.0 (see [Expressions](expressions.md)
and [Patterns](patterns.md)).

`unsafe` is written only in a `rust` block in Voltaic 4, and so are `union`,
`extern` blocks and `static`: the construct sits in a `rust """` item as the
Rust it is, and the `data` it is about, and the calls to its methods, stay
Voltaic. The sample below is the 3.x spelling, `unsafe class` and
`unsafe instance`, which builds until 4.0.0 refuses it and `voltaic migrate`
moves into a `rust` block (`examples/unsafe_class_v4.vlt.md` is the 4.0 form):

{{#include ../../../examples/unsafe_class.vlt.md:2:}}

A function C can call keeps `extern "C"` in its signature, a contextual marker
read only before a string literal, since nothing in it is unsafe:

{{#include ../../../examples/extern_export.vlt.md:2:}}

What is left is **defining a macro**. `tests/unreachable/macro_def.vlt.md` is a
fixture the gate asserts **still fails**, so closing the gap would break the
build until both the grammar document and this chapter are updated: the one
mechanism that stops a reachability table drifting into fiction. A macro is
defined in an inline-Rust fence; see [Calling Rust](../tour/calling-rust.md).
Invoking one has had a surface for a long time
([Modules and metaprogramming](modules.md#macros)).

## The grading

`docs/GRAMMAR.md` grades every Rust construct and is the authority. Its
`UNREACHABLE` rows are what remains out of reach — this chapter does not
list them a second time, so the two cannot disagree.

## Minimum Rust version

Voltaic emits what the pinned toolchain accepts. The generated code is ordinary
Rust of that edition, with no feature gates and no nightly requirement — a
deliberate constraint, because a source-to-source compiler that needs nightly
makes its output less portable than its input.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 18, *Rust reachability*.
