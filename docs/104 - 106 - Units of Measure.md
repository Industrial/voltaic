# 104 — Plan 106: Units of measure

Industrial/voltaic#141. A quantity is written the way physics writes it, `9.81 m/s²`, and
each unit lowers to a newtype, so a unit mismatch is a rustc type error against the `.vlt` and
the machine code is the `f64` arithmetic it replaces.

The idea is F#'s units of measure. Rust's own answer, a newtype per unit with an operator
impl for each combination, is sound and too long to write by hand routinely, which is the
gap this row closes.

## 1. Rulings this plan implements

| Date | Ruling | Where it lands |
|---|---|---|
| 2026-12-09 (#321 row 11a) | A quantity is `9.81 m/s²` or `9.81 m/s^2`; a type is `f64 m/s`, by juxtaposition (#313) | §2 |
| 2026-12-09 | `voltaic fmt` keeps the author's spelling | §6 |
| 2026-12-12, triage 1 | `unit` is a contextual word at item start, recognised by lookahead like `infixl` and `over`; the lexer stays at 38 keywords | §2.1 |
| 2026-12-12, triage 2 | Mixed spellings in one unit (`m/s²·kg^2`) are accepted with no diagnostic; fmt keeps each token as written | §2.2, §6 |
| 2026-12-12, triage 3 | Canonical form is numerator units then denominator units, each in declaration order, powers combined; the Rust name follows (`m/s²` → `MPerS2`); equivalent spellings are one type | §3 |
| 2026-12-12, triage 4 | After a number type or literal a declared unit wins; a signature using one name as both a unit and a type variable is a diagnostic | §2.3 |

## 2. Surface

### 2.1 Declarations

```voltaic
unit m
unit s
unit kg
unit N = kg·m/s²
```

`unit NAME` at the left margin declares a base unit, and `unit NAME = <unit>` a derived one.
`unit` is not a keyword: the parser looks ahead, and the line is a declaration when the name
is followed by the end of the line, or by `=` and a unit the file can resolve. `unit x = pure
x` is still a function named `unit`, and so is `unit : Monad m => a -> m a`. A `=` line that
contains `·` or a superscript is read as a declaration even when it does not resolve, so
`unit N = kg·m` with no `unit kg` is `VLT0141` naming `kg` rather than a parse error.

The parser reads every declaration before the first item (`UnitTable::scan`), so a unit may
be used above its declaration, and a derived unit may name one declared after it.

### 2.2 Unit expressions

A unit is names joined by `/`, `*` or `·`, each with an optional power written as superscript
digits (`s²`, `s⁻¹`) or `^` and an integer (`s^2`, `s^-1`). **It is written without spaces**,
which is what tells `9.81 m/s²` from `x / s`: a spaced operator always ends the unit.
Everything after a `/` is the denominator, so `J/kg·K` is `J/(kg·K)`, the SI reading, and
`a/b/c` is `a/(b·c)`, which is also what left-to-right division gives.

The two spellings may be mixed in one unit, as triage 2 ruled: `kg·m/s^2` is one unit.

### 2.3 Quantities and types

After a numeric literal, a spaced declared unit makes a quantity: `9.81 m/s²`. After a number
type (`i8` … `u128`, `isize`, `usize`, `f32`, `f64`), a spaced declared unit makes a measured
type: `f64 m/s`. In both positions a declared unit wins over the juxtaposition it would
otherwise be, which is triage 4's first half; neither juxtaposition means anything there.

The second half is `VLT0141`: once `m` is a unit, a lowercase `m` anywhere else in the same
signature would be a type variable, and one name has one meaning.

## 3. Lowering

Every unit expression is reduced to a **dimension**: a set of base units with non-zero integer
powers. Its canonical form lists the numerator units, then the denominator units, each in the
order the base units were declared, with powers combined, and the Rust name is that form
spelled out: `m/s²` is `MPerS2`, `kg·m/s²` with `unit m` declared before `unit kg` is
`MKgPerS2`, `s⁻¹` is `PerS`. `m/s²` and `m·s⁻²` are the same dimension and so the same type,
which is triage 3's point: the name cannot change on a cosmetic edit, so `--semver` does not
see one. A dimension with no powers left is the number type itself: `f64 m/m` is `f64`.

Each dimension the file declares or writes down is one generic newtype:

```rust
#[derive(Debug, Clone, Copy, PartialEq, PartialOrd, Default)]
#[repr(transparent)]
pub struct MPerS2<T>(pub T);
```

A base unit's struct is emitted at its declaration, so a `-- |` doc above `unit m` documents
`M`. A derived unit is a `type N<T> = MKgPerS2<T>;` alias at its declaration, and every other
dimension's struct follows the file's items. A quantity is a constructor call,
`MPerS2(9.81)`, and a measured type is `MPerS2<f64>`.

**Operator impls.** Every dimension gets the operations that keep it: `+` and `-` with
itself, unary `-`, `*` and `/` by its number type on the right, `+=`, `-=`, `*=` and `/=`,
and `/` by itself to a plain number. Between two different dimensions, `*` and `/` are
generated only when the result is a dimension in the same set, or no dimension at all (a
product such as `Hz * s`). That is the ticket's *"only unit combinations the program uses"*,
read as a closed world: a program that never names `m/s` gets no `M / S` impl, and writing
one is a rustc error against the `.vlt`. Every impl is generic over the number type with a
`core::ops` bound, so `f32 m` and `f64 m` share one struct, and nothing outside `core` is
named.

A number on the **left** of a quantity, `2.0 * d`, has no impl: Rust would need one per
number type, and the quantity-first spelling `d * 2.0` is always available.

## 4. Lattice

Lattice computes what the emitter writes down and is not a type checker (AGENTS.md). Before
this row, an arithmetic operator whose two sides were resolved unified them, which is right
for `f64 + f64` and wrong for `M<f64> / S<f64>`. In a file that declares units, `*` and `/`
now raise a `Measured` obligation instead (`voltaic-lattice/vlt/measure.vlt`), which the
solver settles once both operands are known: it reads each dimension back off its type's
name, returns the product's or quotient's type for two measured operands, and keeps a
measured operand's type when the other is a plain number. Deferring matters for an unsigned
function, `fall t = 9.81 m/s² * t * t / 2.0`, where `t` is learned from the call site; settling
at generation time read `t` as a number and inferred `MPerS2<S<f64>>`, which
`every_written_signature_in_the_examples_is_the_inferred_one` caught. A quantity is its
measured type over a fresh number hole. A file with no units takes the old path unchanged.

## 5. What rustc checks

The mismatch is rustc's, as AGENTS.md requires: `speed (9.58 s) (100.0 m)` passes an `S` where
an `M` is wanted, which is `E0308` on the `.vlt` line
(`crates/voltaic-cli/tests/check/unit_mismatch.vlt.md`). Adding metres to seconds is `E0308` too,
because `Add` is implemented only for a dimension with itself. Voltaic grows no unit checker
of its own.

`benchmarks/pairs/units.vlt.md` is the zero-cost evidence: `speed d t = d / t * 2.0 - 1.0 m/s`
compiles to the same optimised IR as `d / t * 2.0 - 1.0` over `f64`.

## 6. Formatting

`voltaic fmt` prints a unit exactly as it was written, token by token, in every position: a
declaration, a quantity, a signature, a field, a `const`, a type alias and an ascription. This
is a **deliberate exception** to #321's *one spelling per meaning*, recorded here as the owner
asked on 2026-12-09: rewriting ASCII into characters many keyboards cannot type, or Unicode
into ASCII, would both cost what the ruling was for. Triage 2 extended it to the single
token, so a mixed unit stays mixed.

## 7. Limits

- **Units are per file.** The table is built from the file's own declarations, like
  `infixl`, and a unit declared in a nested `module` is refused. Sharing units across files is
  an import question this row does not answer.
- **A string interpolation** sees the file's units, so `"{(ratio d (0.5 m))}"` works.
- **Patterns** do not take quantities; match on `.0`.
- **Conversion** between units is always explicit: multiply by a quantity whose unit is the
  ratio, or go through `.0`.
