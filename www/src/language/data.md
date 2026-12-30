# Data declarations

{{#include ../../../examples/data.vlt.md:2:}}

*The samples on this page are still written in the 3.x spelling until the examples cross
to Voltaic 4; both spellings build in 4.0's window, and the prose gives the 4.0 one.*

## Type arguments by juxtaposition

{{#include ../../../examples/juxtaposed_types.vlt.md:2:}}

`Vec i32` is `Vec<i32>`, and `Map String (Vec u8)` is `Map<String, Vec<u8>>`:
a head followed by its arguments, each a single word or a bracketed group.
`voltaic fmt` prints this spelling in every type position.

Writing type arguments in `<…>` is **removed in 3.0**: `xs : Vec<i32>` is
`VLT0118`, and the message shows the juxtaposed spelling. Angle brackets remain
where juxtaposition has no spelling: a lifetime (`std.fmt.Formatter<'_>`) and a
const argument. An associated-type binding is juxtaposed in brackets,
`IntoIterator (Item = u64) i`, and a bound is a clause entry before `=>` with
the variable last, `Into String t => t -> String`; the 3.x `given <…>` binder is
retired, with a lifetime bound moving to the signature's `where`.

## Fields are `name Type`

{{#include ../../../examples/juxtaposed.vlt.md:2:}}

A record is `data Point` with one field per line indented beneath it, and a
field is `name Type`, juxtaposed, with no `:`. There are no braces and no
commas: the off-side rule ends the declaration. A record needs no constructor
head, and the constructor takes the type's own name. A single unnamed field
goes on the head's line, `data Tag String`, and variants are `= A | B` rows.

Juxtaposition removes a token per field, and it frees `:` for **ascription**,
which is needed wherever a type is stated against an *expression* rather than
declared beside a name.

The braced forms are **removed in 3.0**: `data Point { x f64, y f64 }` and
`data Point = Point { x : f64, y : f64 }` are each `VLT0118`, and
`voltaic migrate` respells them.

A record is **built with labels**, like a labelled call: `Point x: 1.5 y: 2.5`
on one line, or the constructor alone with one `label: value` per indented line
beneath it. On one line each value is one operand (a name, a literal, a path, a
bracketed expression, a list or a `!` call); a construction passed as an
argument is bracketed, `area (Rect w: 3 h: 4)`. A spread comes last,
`Point y: 7 ...q`, and `x: x` is the shorthand Rust writes `Point { x }`. Fields
may come in any order and are evaluated in the order written. A positional value
or labels on a tuple constructor are `VLT0146`; a missing or unknown field is
rustc's error, reported at the label. **Patterns keep their braces.** The 3.x
literal `Point { x = 1.5, y = 2.5 }` still builds in the window.

## One keyword for both

`data` declares a struct or an enum — which one depends on whether it has
variants. Every `data` declaration emits `use <Name>::*` so that its
constructors are in scope unqualified, and that single fact has a consequence
worth knowing before you organise files: **two enums sharing any variant name
cannot share a module.** `TokenKind.Or` and `Keyword.Or` in one file is
`E0659`, and a pattern match on the bare name then binds instead of matching.

## Records

{{#include ../../../examples/record.vlt.md:2:}}

In a pattern, a field bound to a variable of the same name needs naming only
once; in a construction it is written `x: x`, and the Rust keeps `Point { x }`.

## One-field wrappers and error types

`newtype` and `errors` are retired in Voltaic 4; both are `data`. A wrapper is a
one-field `data` with Rust's own layout attribute above it: `@repr transparent`
then `data Meters f64`. An error type is a `data` whose variants end in their
message, `= Missing String "missing key: {0}"`, and a variant whose one field
is introduced by `from`, `| Parse from std.num.ParseIntError "not a number: {0}"`,
also gets the `impl From` that `?` and propagation use. `from` on a variant
without exactly one field is `VLT0147`. [Errors](errors.md) has the rest.

## Selecting through a path

`(.a.b.c)` selects a nested field. Updating one is an assignment through the
place, `p.addr.zip.code = doubled p.addr.zip.code`: `over`, which wrote the path
once, was removed in Voltaic 4 by the construct census (#536,
`docs/DECLINED.md`), and `voltaic migrate` writes the assignment.

{{#include ../../../examples/optic.vlt.md:2:}}

## Derives are computed

{{#include ../../../examples/derives.vlt.md:2:}}

`Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash` are derived for every
`data` whose fields all support them, and a derive is **not written**.
A `data Point` with fields `x u64` and `y u64` gets all eight. A `data Named` with
`label String` gets seven, because `String` has no `Copy`. A `data Scaled` with `ratio f64` gets five,
because an `f64` has no `Eq`, `Ord` or `Hash` — an intersection over the fields
rather than a special case for floats.

`data !Copy Token` opts out by name, because move semantics are
sometimes the contract.

The direction is deliberately conservative: the emitter reads a field's type as
**text**, so a type it has no table for gets **nothing**. That is when you write
`@derive Debug Clone` on the line above the declaration. The `deriving (…)`
clause is **removed in 3.0** (`VLT0118`), and `voltaic migrate` respells it.
Voltaic adds no derive macros of its own.

## Deriving via a wrapper

{{#include ../../../examples/deriving_via.vlt.md:2:}}

`@derive PartialOrd Ord via Reverse` above a one-field `data` writes each named
class as an impl that builds the wrapper around a **reference** to the field and
asks it: `Reverse(&self.0).cmp(&Reverse(&other.0))`. Nothing is moved or copied,
and the optimised code is what the reversed comparison written by hand compiles
to (`benchmarks/pairs/deriving_via.vlt.md`). `via` is a word only inside `@derive`.

Three rules decide what qualifies, and breaking one is `VLT0151`, which names it:

- the `data` has exactly one field and no type parameters;
- each class's methods take only `&Self` and none returns `Self`, which
  allows `PartialEq`, `Eq`, `PartialOrd`, `Ord`, `Hash`, `Debug` and `Display`, and
  refuses `Clone`, `Default` and the arithmetic classes;
- the wrapper can be built from a reference: `std.cmp.Reverse` (import it), or a
  `data` whose one field's type is its own type parameter, declared in this file
  or imported from another file or crate.

A delegated class is taken out of the computed set. Delegating any of `PartialEq`,
`Eq`, `PartialOrd`, `Ord` and `Hash` takes all five out, so a derived comparison
never disagrees with a delegated one: write every one of them you want after the
`@derive`, and rustc reports one you forgot (`Ord` needs `PartialOrd`).

## Visibility

{{#include ../../../examples/visibility.vlt.md:2:}}

`pub` is public; `pub(crate)` is crate-visible. Default is private, and
private means *visible in the defining module and its descendants* — the same
rule as Rust's, which matters when flattening a module tree moves an item away
from the code that used it.

## Typestate

{{#include ../../../examples/typestate.vlt.md:2:}}

`@states` makes each constructor a zero-sized struct and the declaration a
sealed trait over them. `data DoorState s => Door s` is then a record whose
type says which state it is in: `Door Open` and `Door Closed` are different
types, a block headed `Door Closed` holds the members that exist only in that
state, and calling one in another state is rustc's `E0599`, reported against
the `.vlt`. The state costs nothing at run time: it is a `PhantomData` field
the compiler fills in, and every state shares the record's fields.

## Open records

{{#include ../../../examples/open_record.vlt.md:2:}}

`{ name String .. }` is the type of a parameter that takes any record with a
`name` field of type `String`: the fields the function reads, each written as in
a `data` declaration, then `..` for the rest. A borrowed record becomes a generic
over a generated field-access trait, with one impl for each record the function
is called with, so the function is compiled once per record by rustc and
costs what a hand-written copy would. A `pub` one may be called from another file
or crate: the trait is published, and the file that declares a record implements
it when it calls the function with that record. A body that moves a field out of a record it
owns is copied once per record instead. Calling it with a record that lacks a
field, or has it at another type, is `VLT0311`, which names the field and the
record.

## Records over a type constructor

{{#include ../../../examples/wrapped_data.vlt.md:2:}}

A record whose fields apply a parameter, `name (f String)`, is written once and
used at several wrappers. Rust has no type over a type constructor, so each use
becomes its own plain struct, named by joining the two names: `User Option` is
`UserOption`, whose fields are `Option<String>`, and `User Vec` is `UserVec`.
There is no built-in identity wrapper; `type Id a = a` stands in for one, and
`User Id` is `UserId`, whose fields are plain `String`s. A record literal
`User { … }` becomes the struct its expected type names, so write the type where
nothing else says it. A struct name another type already has is `VLT0166`, and a
record whose wrapper nothing fixes is `VLT0167`.

## Linear types

{{#include ../../../examples/linear.vlt.md:2:}}

`@linear` above a `data` makes every value of the type one that must be
*consumed* on every path: passed by value to a function that takes it,
returned, or destructured by a pattern. Rust lets any value drop, so this is a
check rustc cannot make, and Voltaic makes it: a value still held at the end of
its scope, at a `return`, a `break` or a propagated error is `VLT0602`, naming
that exit. A branch that consumes the value while its sibling does not is the
same error, reported on the sibling. The emitted Rust is the unmarked program's
plus `#[must_use]` on the type, and nothing else.

Borrowing does not consume: `peek tx`, whose parameter is `&Transaction`,
leaves `tx` held. Inside the type's
own members the receiver is where the obligation ends, so `commit` destructures
`it`. In this first version a linear value is never handed to anything that
cannot promise to consume it — a generic parameter (including `drop`), a
closure, a collection — and is never stored in a field of a type that is not
itself `@linear`, a tuple included. `Ok`, `Err` and `Some` are the exception, so
a fallible constructor can return `Result Transaction E`.

**The guarantee stops at a panic.** An unwinding panic drops the value whatever
Voltaic has checked, because that is what Rust does on unwind. A crate that
needs the stronger guarantee rules panics out of the code that holds linear
values with `voltaic sig --deny panic`. The check also follows a value only
from where its type is written in the file — a typed parameter or binding, a
constructor, or a call to a function declared here to return it — so a value
whose type only inference knows is not tracked, and a `@linear` type is
checked in the file that declares it.

## Constants, aliases, unit and tuple structs

{{#include ../../../examples/constants.vlt.md:2:}}

A module-scope value is written with its type and no keyword, `LIMIT : u32 = 10`,
and emitted `const` (`pub const` when published); `const` is inferred, not
written. A private function that is pure, total and built from const-safe
operations on primitives is emitted `const fn` with no marker; a published one
never is.

## Computed constants

A constant is evaluated by rustc while it compiles, so a lookup table needs no
build script. A comprehension or a fold in a const's value is written as index
loops in a block, which a const may run; Voltaic evaluates nothing itself.

{{#include ../../../examples/const_eval.vlt.md:2:}}

A comprehension fills an array `[T; N]` of a primitive `T`, from integer ranges
and arrays, with no guard. A fold's step is a lambda written in place. The value
may call `const` functions and use pattern rows and ladders. Anything a `const fn`
cannot run is `VLT0145` before rustc starts: `io`, `async` or `fail` in a
callee's row, `?`, `mut` on anything but the const's own locals, a heap type, a
trait method, a closure, or a call to a function not marked `const`.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 9, *Data declarations*.
