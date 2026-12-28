# Patterns

Rust's patterns, plus the forms that let a pattern be used where Rust needs a
match arm.

{{#include ../../../examples/case.vlt.md:2:}}

## Pattern rows fold into `match`

The multi-arm form, shown above, is a column of **pattern rows**, `| age is
13 or 14 or 15 =`, one per arm. `case` and `of` are removed keywords and each
is `VLT0118`, naming the rows. The rows are indented under the binding and the
off-side rule ends the construct — there is no closing brace and no comma
between arms. **Two or more pattern rows on one scrutinee fold into a single
Rust `match`**, so rustc checks them for exhaustiveness. A lone row is an
`if let`.

The same rows work **in the middle of a body**, as an arm of a ladder: see
[Bindings and control flow](bindings.md). Multi-clause definitions are pattern
rows on a function's parameters, and lower to a `match` too. `voltaic migrate`
respells `case … of` as rows.

A pattern test is also an ordinary `bool`: `ready = head is Some _ and armed`. After `is`, `or` continues the pattern, so a disjunction brackets the test: `(head is None) or late`.
See [Expressions and operators](expressions.md).

## Guards and literal clauses

A clause may match a literal, as `fib 0 = 0` does, and a `| condition =` row
under a clause is a guard on it. `or` joins alternatives and a range is a
pattern, so `age is 13 or 14 or 15` and `n is 0..=9` need no guard. A guard is
for the cases that need a whole expression:

{{#include ../../../examples/guards.vlt.md:2:}}

## Record patterns and destructuring

{{#include ../../../examples/destructuring.vlt.md:2:}}

Field punning works: naming a field binds it to a variable of the same name.
The `...` rest pattern is **declined** — see
[Declined and unreachable](../reference/declined.md).

## Or-patterns

{{#include ../../../examples/or_pattern.vlt.md:2:}}

`1 | 2` joins alternatives, at the top of a pattern or inside a tuple. A `|`
that follows a pattern on the same line never meets the `|` that opens a ladder
row, and `or` keeps working beside it.

## `ref` and `ref mut`

{{#include ../../../examples/ref_pattern.vlt.md:2:}}

`ref a` and `ref mut a` bind by reference, as in Rust. `ref` is not reserved: it
is a binder marker only where a pattern starts with it.

## Pattern synonyms

{{#include ../../../examples/synonym.vlt.md:2:}}

A pattern given a name and reused. Rust has no pattern abstraction at all — a
pattern cannot be named, reused or parameterised, and `macro_rules!` does not
reach the ergonomics — so this is expressiveness Rust has no counterpart for,
and it costs **no type knowledge whatsoever**. The lowering is textual
substitution at emit time, so rustc performs every check it would have on the
written-out pattern.

## Binary patterns

{{#include ../../../examples/binary_pattern.vlt.md:2:}}

Erlang's bit syntax, over a `&[u8]`. `<<version:4, ihl:4, rest @ ..>>` names
each field and its width in bits, and lowers to a Rust **slice pattern** with
one element per byte, so rows on one slice still fold into a `match` that rustc
checks for coverage. The fields become `let`s that shift and mask the bytes
they cover.

Fields are read in **runs** whose widths add up to whole bytes: a run is read
big-endian into the smallest unsigned integer that holds it, so a field may
cross a byte boundary, and a run that stops part-way through a byte is refused
as `VLT0138`. A field is at most 64 bits wide and binds the smallest of `u8`,
`u16`, `u32` and `u64` that holds it; the tail, `rest @ ..` or `..`, binds the
rest of the slice, and without one the slice must be exactly as long as the
fields. A **literal** field is a pattern, never a guard: whole bytes become
byte literals and a literal in the high bits of a byte becomes a range, so
`4:4` is `0x40..=0x4F`. Any other literal is refused. A binary pattern is the
whole pattern of an `is` test, a binding or a `pattern` synonym, never one
part of a larger pattern.

A pattern of eight or nine bytes lowers to a slice pattern wider than rustfmt's
`array_width`, so the emitter puts one element per line, as rustfmt does:

{{#include ../../../examples/binary_pattern_wide.vlt.md:2:}}

## Binary construction

{{#include ../../../examples/binary_construction.vlt.md:2:}}

The same spelling in **expression** position builds bytes instead of reading
them (#466): `<<version:4, ihl:4, tos:8, total_len:16, rest>>`. The fields are
packed in exactly the runs a binary pattern reads, by the same rule, so a
construction matched back with the same layout gives back its fields.

- **Packing.** Each run is big-endian. A one-byte run is written straight into
  its byte; a wider run is assembled in the smallest unsigned integer that holds
  it and written with `to_be_bytes`, so a field may cross a byte boundary. Every
  field is evaluated once, left to right, then the tail.
- **Result.** With no tail the result is a fixed array, `[u8; N]` — every width
  is a literal, so `N` is known where it is written. A last element with no
  width is the **tail**: its bytes are appended, and the result is a `Vec u8`.
- **Too wide.** A **literal** too wide for its field is refused, `VLT0164`: the
  mistake is visible where it is written, and nothing is lost by saying so. A
  **computed** value is **masked** to its width. Checking it at run time would
  need a panic or a `Result`, and the construction would stop being a plain
  value; masking is what Erlang's bit syntax does, and it is what the reading
  side already does, so a round trip keeps exactly the bits that fit.
- **Operands.** A field's value is a name, a literal, a field or a bracketed
  expression — `(len xs):16`, not `len xs:16` — because `>>` closes the
  construction. `<<` opens one only where an operand is expected: after an
  operand it is still the shift, and `(<<a:8>>)` is a construction, not a
  section, because a `:` follows its first operand.
- **Refused.** A run ending inside a byte, a width outside 1 to 64, a run over
  128 bits, a missing width before the last element and an empty construction
  are `VLT0163`; a pattern's spelling — `_`, `..` or `rest @ ..` — is
  `VLT0165`, since a construction writes every bit and its tail is the value
  itself.

`benchmarks/pairs/binary_construction` compiles to the same optimised IR as a
hand-written `to_be_bytes` builder.

### Little-endian fields

A field may name its byte order, `length:16/le` (`/be` is the default and is never
required). A little-endian field is whole bytes on a byte boundary, so it is its own
run, read with `from_le_bytes` or written with `to_le_bytes` over exactly its own
bytes (#467).

{{#include ../../../examples/binary_little_endian.vlt.md:2:}}

## Exhaustiveness is rustc's

Voltaic does not check that a set of pattern rows covers its scrutinee, and
will not grow a checker that does: rows on one scrutinee fold into a `match`
and **rustc checks that `match` for exhaustiveness**. Voltaic's inference
engine computes what the emitter writes down; deciding whether a program is
*well-typed* stays rustc's, and so does exhaustiveness. Rust already errors on a non-exhaustive
match, against your `.vlt` through the diagnostic remap, so a second checker
could only disagree with the first.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 6, *Patterns*.
