# Collections

```voltaic
{{#include ../../../examples/arrays.vlt}}
```

## Comprehensions, at two levels

```voltaic
{{#include ../../../examples/comprehension.vlt}}
```

A comprehension builds a collection from a generator, optional filters, and an
expression. The two levels are the simple form and the nested form; the second
exists because a flat comprehension over a nested source reads as a bug.

## Parallel comprehensions

```voltaic
{{#include ../../../examples/parallel.vlt}}
```

`par` before a list comprehension runs its body on several threads and keeps
the order the sequential comprehension gives. The source is cut into one chunk
per core and each chunk runs on its own thread inside `std::thread::scope`, so
nothing outside `std` is needed. The body may only panic: one that prints,
writes through `mut`, suspends, fails or may not return is refused with
`VLT0154`, because those are the effects threads would race on or that would
need a runtime. A panic in a worker reaches the caller with its own message.
`par` is a word only directly before `[`.

## Broadcasting

```voltaic
{{#include ../../../examples/broadcast.vlt}}
```

An operation applied to a collection distributes over its elements, which
removes the most common one-line `map`. `.+ .- .* ./` are the element-wise
forms of the four arithmetic operators: `prices .* quantities` multiplies two
slices pairwise after checking their lengths match, `prices .* 0.5` scales
every element, and two arrays give an array whose length rustc checks. The
lowering is chosen from both operands' types, and a broadcast whose types
Voltaic cannot see is refused rather than guessed. Where it is not what you want, the
explicit `.map` with a lambda is still the shorter thing to read — and under
`.map`, `.filter` and `.all` the explicit lambda is already minimal, because
`(.f)` is a field section rather than a method reference.

## Collect targets

A comprehension's result type is chosen by its target, so the same expression
builds a `Vec`, a `HashMap` or a `String` depending on what receives it. The
mechanism is Rust's `collect`, spelled so the target is visible at the point
the collection is built.

## Literals

Array, slice, tuple and map literals, plus `%w` for a word list — the one
sigil-shaped literal the surface budget paid for.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 10, *Collections*.
