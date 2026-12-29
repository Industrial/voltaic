# Collections

{{#include ../../../examples/arrays.vlt.md:2:}}

## Comprehensions, at two levels

{{#include ../../../examples/comprehension.vlt.md:2:}}

A comprehension builds a collection from an expression, one or more generators
(`x in xs`) and optional filters, separated by commas. Several generators nest,
the first outermost.

**The brackets choose the container.** `[n | n in xs]` collects into a `Vec`,
`{c | c in xs}` into a `BTreeSet`, and `{k: v | k in xs}` into a `BTreeMap`. An
ascription overrides the default, as `{c | c in xs} : std::collections::HashSet
i32` does above, and a `[…]` used as an argument or as a function's result
still takes its container from there. There is no set or map *literal*: write
the comprehension, or call the constructor.

## Parallel comprehensions

{{#include ../../../examples/parallel.vlt.md:2:}}

`par` before a list comprehension runs its body on several threads and keeps
the order the sequential comprehension gives. The source is cut into one chunk
per core and each chunk runs on its own thread inside `std::thread::scope`, so
nothing outside `std` is needed. The body may only panic: one that prints,
writes through `mut`, suspends, fails or may not return is refused with
`VLT0154`, because those are the effects threads would race on or that would
need a runtime. A panic in a worker reaches the caller with its own message.
`par` is a word only directly before `[`.

## Broadcasting

`.+ .- .* ./` were removed in Voltaic 4 by the construct census (#536,
`docs/DECLINED.md`): nothing outside their own example used them. Write the
iteration they stood for, `xs.iter!.zip ys.iter!` mapped with the operator.

## Collect targets

Under the default the brackets set, the mechanism is Rust's `collect`, so a
comprehension builds whatever its expected type can be collected into: a
`HashMap`, a `String`, a `VecDeque`. Ascribe the comprehension, or let the
signature it is returned through say so.

## Literals

Array and tuple literals are Rust's, `[1, 2, 3]` and `(a, b)`, and `vec![1, 2]`
is Rust's macro. There is no word-list literal.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 10, *Collections*.
