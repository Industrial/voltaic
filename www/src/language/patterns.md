# Patterns

Rust's patterns, plus the forms that let a pattern be used where Rust needs a
match arm.

```voltaic
{{#include ../../../examples/case.vlt}}
```

## Pattern rows fold into `match`

The multi-arm form, shown above, is a column of **pattern rows**, `| age is
13 or 14 or 15 =`, one per arm. `case` and `of` are deleted keywords and each
is `VLT0118`, naming the rows. The rows are indented under the binding and the
off-side rule ends the construct — there is no closing brace and no comma
between arms. **Two or more pattern rows on one scrutinee fold into a single
Rust `match`**, so rustc checks them for exhaustiveness. A lone row is an
`if let`.

The same rows work **in the middle of a body**, as an arm of a ladder: see
[Bindings and control flow](bindings.md). Multi-clause definitions are pattern
rows on a function's parameters, and have lowered to a `match` since
generation 1. `voltaic migrate` respells `case … of` as rows.

## Relational and logical patterns

A pattern may be a comparison (`> 0`) or a combination (`> 0 and < 10`), which
removes the most common reason to write a guard. Guards remain for the cases
that need a whole expression:

```voltaic
{{#include ../../../examples/guards.vlt}}
```

## Record patterns and destructuring

```voltaic
{{#include ../../../examples/destructuring.vlt}}
```

Field punning works: naming a field binds it to a variable of the same name.
The `...` rest pattern is **declined** — see
[Declined and unreachable](../reference/declined.md).

## Or-patterns

```voltaic
{{#include ../../../examples/or_pattern.vlt}}
```

`1 | 2` joins alternatives, at the top of a pattern or inside a tuple. A `|`
that follows a pattern on the same line never meets the `|` that opens a ladder
row, and `or` keeps working beside it.

## `ref` and `ref mut`

```voltaic
{{#include ../../../examples/ref_pattern.vlt}}
```

`ref a` and `ref mut a` bind by reference, as in Rust. `ref` is not reserved: it
is a binder marker only where a pattern starts with it.

## Pattern synonyms

```voltaic
{{#include ../../../examples/synonym.vlt}}
```

A pattern given a name and reused. Rust has no pattern abstraction at all — a
pattern cannot be named, reused or parameterised, and `macro_rules!` does not
reach the ergonomics — so this is expressiveness Rust has no counterpart for,
and it costs **no type knowledge whatsoever**. The lowering is textual
substitution at emit time, so rustc performs every check it would have on the
written-out pattern.

## Exhaustiveness is rustc's

Voltaic does not check that a set of pattern rows covers its scrutinee, and
will not grow a checker that does: rows on one scrutinee fold into a `match`
and **rustc checks that `match` for exhaustiveness**. Generation 2 added an inference engine, which computes what
the emitter writes down; deciding whether a program is *well-typed* stays
rustc's, and so does exhaustiveness. Rust already errors on a non-exhaustive
match, against your `.vlt` through the diagnostic remap, so a second checker
could only disagree with the first.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 6, *Patterns*.
