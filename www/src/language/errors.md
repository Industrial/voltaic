# Errors

Rust's `Result` and `Option`, with the few operators that remove the
boilerplate around them.

{{#include ../../../examples/errors.vlt.md:2:}}

*The samples on this page are still written in the 3.x spelling until the examples cross
to Voltaic 4; both spellings build in 4.0's window, and the prose gives the 4.0 one.*

## Errors propagate by default

{{#include ../../../examples/propagate.vlt.md:2:}}

In a function returning `Result` or `Option`, a call the compiler knows can
fail, of the same kind, passes its failure up with no mark: `x = parse a` is
Rust's `let x = parse(a)?;`. Whether a call propagates depends on where its
value goes. A statement, the function's tail, `~`, a parameter or ascription
typed `Result` or `Option`, the scrutinee of `is` and the left of `else` keep
the value; a payload position, or a fresh binding used as one, propagates. `~e`
keeps a fallible value as a value: `r = ~parse a` then `r is Ok v`. A function
with no written signature gets its inferred error union. Every file does this;
the 3.x attribute `@!voltaic::propagate`, which once switched it on, now says
nothing and warns (`VLT0118`), and `voltaic migrate` deletes it.

A call whose type the compiler cannot see is not propagated; write its
signature, import the dependency's (`voltaic sig --import`), or keep `?`.

## `?` still propagates

{{#include ../../../examples/fallible.vlt.md:2:}}

As Rust's, and legal everywhere. One trap, found the hard way: **`?` binds
inside a parenthesised argument**, so where you put the parentheses changes what
is propagated.

## `else`, `.must` and `~`

{{#include ../../../examples/coalesce.vlt.md:2:}}

`e else v` is `e`'s value, or `v` when `e` is `None` or `Err`. The fallback is
evaluated only when taken, and the row of the value on the left decides the
lowering, so `Option` and `Result` share one spelling.

The value on the left must be one the compiler knows can fail or be absent: a
call to a function or member declared with an `Option` or `Result` result, or a
name whose type is written, as in `held : Option u32 = …` followed by
`(held else 7)`. The compiler has no signatures for the standard library or for
a Rust crate unless they are imported (`voltaic sig --import`), so on a call
into one (`std.env.var "HOME"`, `(m.get "a").copied!`) write `.unwrap_or v` or
`.unwrap_or_else (e -> …)`, or bind the value with its type first; `VLT0701` and
`VLT0704` say so.

{{#include ../../../examples/else_must.vlt.md:2:}}

`e else x -> body` also binds the error. `.must!` unwraps and panics on
failure. `~e` keeps a fallible value as a value instead of propagating it.

`catch`, `??` and `try` are **removed in 3.0**: each is `VLT0118`, and `voltaic
migrate` respells them (see `docs/MIGRATION.md`).

## Typed domain errors are `data`

{{#include ../../../examples/error_data.vlt.md:2:}}

A `data` declaration whose variants carry a **trailing string literal** is an
error type: the message is the literal, and the enum, its `Display` and its
`Error` implementation all come from the shape rather than being written out.
`Invalid String u32 "invalid value {0} at line {1}"` numbers its payload
positionally. The `Error` impl is what makes the type usable as a
`Box<dyn Error>`, and the example asserts it by compiling — a missing one does
not coerce.

A variant with one field introduced by `from`,
`| Parse from std.num.ParseIntError "not a number: {0}"`, also writes the
`From` conversion propagation needs. The dedicated `errors` declaration that
`examples/errors.vlt.md` at the top of this chapter uses is the 3.x spelling of
the same type; it is retired in Voltaic 4 and `voltaic migrate` respells it as
`data`.

## An unwritten error type is inferred

{{#include ../../../examples/error_union.vlt.md:2:}}

A function with no written signature whose `?` sites raise several error types
gets one generated enum, named after it: `load` above returns
`Result<u16, LoadError>`, and `LoadError` has a variant per member (`Parse`,
`Range`, `ParseInt`), a `From` impl per member so each `?` converts unchanged,
and `Display` and `std::error::Error`. One member is the error itself, and a
callee's union is one variant of its caller's. Write the error type and it is
respected.

## `.unwrap` is discouraged, not forbidden

`.unwrap!` raises `VLT1001`; `.must!` is the spelling that says the panic is
intended. If you do mean `unwrap`, say so on the line above with
`@voltaic::allow unwrap` — an attribute the compiler consumes, so it never
reaches rustc, which would reject it as an unknown lint.

## Optional chaining and the panic family are retired

Both existed and both are gone. The reasoning is in
[Declined and unreachable](../reference/declined.md).

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 12, *Errors*.
