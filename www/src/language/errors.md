# Errors

Rust's `Result` and `Option`, with the few operators that remove the
boilerplate around them.

```voltaic
{{#include ../../../examples/errors.vlt}}
```

## `?` propagates

```voltaic
{{#include ../../../examples/fallible.vlt}}
```

As Rust's. One trap, found the hard way: **`?` binds inside a parenthesised
argument**, so where you put the parentheses changes what is propagated.

## `else`, `.must` and `~`

```voltaic
{{#include ../../../examples/coalesce.vlt}}
```

`e else v` is `e`'s value, or `v` when `e` is `None` or `Err`. The fallback is
evaluated only when taken, and the row of the value on the left decides the
lowering, so `Option` and `Result` share one spelling.

The value on the left must be one the compiler knows can fail or be absent: a
call to a function or member declared with an `Option` or `Result` result, or a
name whose type is written, as in `held : Option u32 = …` followed by
`(held else 7)`. The compiler has no signatures for the standard library or for
a Rust crate, so on a call into one (`std::env::var "HOME"`,
`(m.get "a").copied ()`) write `.unwrap_or v` or `.unwrap_or_else (\e -> …)`,
or bind the value with its type first; `VLT0701` and `VLT0704` say so.

```voltaic
{{#include ../../../examples/else_must.vlt}}
```

`e else x -> body` also binds the error. `.must` unwraps and panics on failure.
`~e` keeps a fallible value as a value instead of propagating it, which matters
under implicit propagation, below.

## Implicit propagation

```voltaic
{{#include ../../../examples/propagate.vlt}}
```

A file that opens with `@!voltaic::propagate` propagates a known-fallible call
whose value is used, with no `?` written; `~` opts one call out. A call in
statement position, its value discarded, is never propagated. Without the
attribute nothing changes, and `?` stays valid in both modes.

`catch`, `??` and `try` are **removed in 3.0**: each is `VLT0118`, and `voltaic
migrate` respells them (see `docs/MIGRATION.md`).

## Typed domain errors are `data`

```voltaic
{{#include ../../../examples/error_data.vlt}}
```

A `data` declaration whose variants carry a **trailing string literal** is an
error type: the message is the literal, and the enum, its `Display` and its
`Error` implementation all come from the shape rather than being written out.
`Invalid String u32 "invalid value {0} at line {1}"` numbers its payload
positionally. The `Error` impl is what makes the type usable as a
`Box<dyn Error>`, and the example asserts it by compiling — a missing one does
not coerce.

The older spelling is a dedicated `errors` declaration, which
`examples/errors.vlt` at the top of this chapter uses for the same type. It
still parses in 3.0 and builds to the same output, and it is the one form with
a `from` row, which writes the `From` conversion `?` needs. Prefer `data` for a
new error type.

## An unwritten error type is inferred

```voltaic
{{#include ../../../examples/error_union.vlt}}
```

A function with no written signature whose `?` sites raise several error types
gets one generated enum, named after it: `load` above returns
`Result<u16, LoadError>`, and `LoadError` has a variant per member (`Parse`,
`Range`, `ParseInt`), a `From` impl per member so each `?` converts unchanged,
and `Display` and `std::error::Error`. One member is the error itself, and a
callee's union is one variant of its caller's. Write the error type and it is
respected. Not yet under implicit propagation: there, write the signature.

## `.unwrap` is discouraged, not forbidden

`.unwrap` raises `VLT1001`; `.must` is the spelling that says the panic is
intended. If you do mean `unwrap`, say so on the line above with
`@voltaic::allow unwrap` — an attribute the compiler consumes, so it never
reaches rustc, which would reject it as an unknown lint.

## Optional chaining and the panic family are retired

Both existed and both are gone. The reasoning is in
[Declined and unreachable](../reference/declined.md).

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 12, *Errors*.
