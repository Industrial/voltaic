# Rust reachability

What a Voltaic program can express, stated as a map rather than a promise.

```voltaic
{{#include ../../../examples/reachability.vlt}}
```

That file is the map, it is in CI, and it is the honest answer.

## Five constructs have no surface

Macro definitions, raw borrows (`&raw const`, `&raw mut`), `as` casts, `ref` and
`ref mut`, and `|` or-patterns.

`unsafe trait` and `unsafe impl` are `unsafe class` and `unsafe instance`:

```voltaic
{{#include ../../../examples/unsafe_class.vlt}}
```

and a function C can call carries `extern "C"` in its signature:

```voltaic
{{#include ../../../examples/extern_export.vlt}}
```

Each has a fixture under `tests/unreachable/` that the gate asserts **still
fails**. So closing a gap breaks the build until both the grammar document and
this list are updated — the one mechanism that stops a reachability table
drifting into fiction.

Every one of them is reachable through the inline-Rust fence in the meantime;
see [Calling Rust](../tour/calling-rust.md).

## The grading

`docs/GRAMMAR.md` grades every Rust construct and is the authority. Its
`UNREACHABLE` rows are where the five above come from — this chapter does not
list them a second time, so the two cannot disagree.

## Minimum Rust version

Voltaic emits what the pinned toolchain accepts. The generated code is ordinary
Rust of that edition, with no feature gates and no nightly requirement — a
deliberate constraint, because a source-to-source compiler that needs nightly
makes its output less portable than its input.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 18, *Rust reachability*.
