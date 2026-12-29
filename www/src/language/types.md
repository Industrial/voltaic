# Types, generics, async and traits

All four are Rust's, spelled for the off-side rule. Voltaic adds no type
system of its own: what it infers, it writes into the generated Rust, and
rustc checks it.

{{#include ../../../examples/generic.vlt.md:2:}}

*The samples on this page are still written in the 3.x spelling until the examples cross
to Voltaic 4; both spellings build in 4.0's window, and the prose gives the 4.0 one.*

## Type expressions

Rust's types: paths, references, tuples, slices, `impl Trait`, `dyn Trait`.
Type arguments are **juxtaposed**, `Vec i32` and `Result u8 String`, with
brackets for a nested application, `Option (Vec u8)`;
[Data declarations](data.md#type-arguments-by-juxtaposition) has the example.
Written in signatures after `:` and between `->`s. A function type is a
parenthesised arrow, and its position decides the Rust type: in a parameter or
a result `(A -> B)` is `impl Fn(A) -> B`, and anywhere else (a field, a variant,
a type argument, an arrow inside an arrow) it is a `fn` pointer. A prefix
overrides that: `fn (A -> B)` is a pointer anywhere, `dyn (A -> B)` is
`dyn Fn(A) -> B`, and `impl FnMut (A -> B)` or `dyn FnOnce (A -> B)` name
their trait. A multi-argument function is curried in the arrow and uncurried in
the Rust. A local binding's ascription with an arrow is still `VLT0136` in the
window. `impl`, `dyn` and `fn` are contextual words, not keywords.

{{#include ../../../examples/ascription.vlt.md:2:}}

Ascription pins a type at an expression. The parenthesis in
`(Box.new h) : T` is load-bearing in the *source* — it ascribes the call
rather than `h` — and is not needed in the output.

## Function pointers

In a record field or a constructor's argument an arrow is Rust's function
pointer: `f (t -> t)` is `f: fn(T) -> T`, and `Fold (i32 -> i32 -> i32)` is a
variant holding `fn(i32, i32) -> i32`. A field holding one is called by
bracketing the field: `(op.f) x`. Unbracketed, `op.f x` is the method call
`op.f(x)`. The 3.x spelling `fn(A) -> B`, which the sample uses, still builds in
the window.

{{#include ../../../examples/function_pointer.vlt.md:2:}}

## `where`, in its other role

In a signature, `where` carries Rust's predicates verbatim:
`where i::IntoIter: Clone`, and a lifetime bound, `where 'b: 'a`. Position is what distinguishes this from the
local-definition `where` of [Functions](functions.md), and the two cannot
appear in the same place.

## Generic lists are synthesised, and bounds go before `=>`

{{#include ../../../examples/binder.vlt.md:2:}}

The generic list is **synthesised**: a lowercase type name is a type variable,
and the list is the order of first appearance. A bound is a clause entry before
`=>`, with the variable last and any type arguments juxtaposed:
`Into String t => t -> String`, `?Sized t => &t -> usize`,
`IntoIterator (Item = u64) i => i -> u64`. A lifetime bound, or a bound on a
path, goes in the signature's `where`. An `ALL_CAPS` array length that names no
constant in scope is a const parameter, so `[u8; N] -> u8` declares
`const N: usize`. The clause emits a Rust `where`.

`given <…>`, the 3.x hatch that carried Rust's parameter list verbatim, is
retired in Voltaic 4; the sample still uses it, and `voltaic migrate` hoists its
bounds into the clause.

## Classes and instances

{{#include ../../../examples/class.vlt.md:2:}}

`class` is `trait`. There is **no `instance` keyword**: an instance is a
block under its `data`, headed by the class and its arguments (`Shape`, then
`area = side * side` indented beneath it), or an equation whose **receiver
pattern** names the type, `area (s Square) = …`. A foreign class keeps its path,
a `std.fmt.Display` block under `data Square`; a class with arguments heads its
block with them, `Scale f64`; a constrained instance keeps its clause on the
header, `Display a => Display` under `data Shouted a`; and an attribute on the
inherent impl goes on a `Self` block. A member with no receiver is written the
way it is called, `Counter.start n = …`. An associated constant or type is owned
by its type: `SIDES Square : u32 = 4`, `type Item Square = f64`.

An instance for a type declared in another file, a foreign type or a type
constructor is a **top-level** class block, the 3.x `instance` header with the
word deleted (#530): `Shape u32`, `std.fmt.Display Square`, `Monad Option`.
`unsafe` traits and impls are written in a `rust` block. A
member whose body does not settle its type is `VLT0128`, *"cannot infer a
signature"*; see [Functions](functions.md).

In a class declaration a method's receiver is written as its type, `Self`,
`&Self` or `&mut Self`, which lower to `self`, `&self` and `&mut self`. Only the
first parameter is a receiver.

{{#include ../../../examples/class_self_receiver.vlt.md:2:}}

## Specialised classes

{{#include ../../../examples/specialised.vlt.md:2:}}

A class over a type constructor, `class Monad m`, is never a trait. Each
instance says in `@voltaic::lowering …` how its bind is written in Rust:
`statement` makes each `do` row a `let a = row?;`, `closure` nests one
`.and_then` or `.flat_map` per row, and `parameter` writes the instance's type as
a function of a state it threads through every call. A function whose signature
bounds a variable by such a class, like `both`, is a **template**: it is copied
once per constructor it is called at, as `__vlt_both_option` and
`__vlt_both_result` here, so the generated Rust has no trait, no `dyn` and no
generic over the class. A template's signature is always written, because
inferring that generality would be a choice rather than a computation.

`Iterator` and `Future` are traits, so an instance over one reads `m<x>` as
`impl Iterator<Item = X>` or `impl Future<Output = X>`. The full design is
`docs/103 - 105 - Specialised Classes.md`.

### Resumable `do`

`@voltaic::lowering resumable derives "Clone Debug"` above an instance makes the
`do` that is the whole body of a function returning that instance's type a
**state machine you can hold**: a `pub enum` with one variant per bind, holding
the values live there, plus `Done`, and a `step` that runs to the next bind. A
running block is then data. It can be stored, copied if its derives allow, and
resumed, each state at most once. Binds may sit in the block, in a branch, or
in a cursor loop; a bind nested in an expression is `VLT0186`, one inside a bare
`loop` is `VLT0187`, and a borrow live across a bind is `VLT0134`.

`@voltaic::lowering statement lift = <path>` is the **fused** form for an
instance over a future: the whole `do` becomes one `async move` block handed to
the function you name. Neither has an example in this book;
`crates/voltaic-cli/tests/run/resumable_do.vlt.md` is a program that runs, and
`docs/125 - 127 - Resumable Do.md` is the design.

## Units of measure

{{#include ../../../examples/units.vlt.md:2:}}

`unit m` declares a unit and `unit N = kg·m/s²` derives one. A quantity is a
number and its unit, `9.81 m/s²`, and a type puts the unit after its number
type, `f64 m/s`. A unit is written without spaces, so `x / s` is still
division. Each unit becomes a `#[repr(transparent)]` wrapper struct with the operator
impls the file needs, so seconds passed where metres belong is a rustc error on
your line, and the compiled code is plain `f64` arithmetic.

The same program in ASCII, which means the same thing and generates the same
Rust:

{{#include ../../../examples/units_ascii.vlt.md:2:}}

`voltaic fmt` keeps whichever spelling you wrote. The design, including how a
unit's Rust name is chosen, is `docs/104 - 106 - Units of Measure.md`.

A `pub unit` is imported like any other name, from another file of the crate or
from another crate: `import crate::measure::{m, s}`. Its wrapper and its
arithmetic are declared once, by the file that declares the unit, for every
dimension that file uses or derives, so the importing file writes none of them
and imports the types it names. A dimension the declaring file never wrote, such
as `m/s²` from a file that only uses `m/s`, has no type to import and is
`VLT0141`: derive it there, `pub unit mps2 = m/s²`.

## Ranged integers

{{#include ../../../examples/ranged.vlt.md:2:}}

`data Percent = 0..=100` is a wrapper over the smallest integer that holds the
range, here `u8`; a type after the range, as in `data Port = 1..=65535 u16`,
picks it instead. A literal is checked against the range where you write it, so
`p : Percent = 150` is an error on your line. Any other value goes through
`Percent.new`, which returns `None` outside the range, and `get` reads the
value back. There are no operators on the type: do arithmetic on `get` and pass
the result back through `new`. The design is
`docs/111 - 113 - Ranged Integers.md`. Ranged integers are part of the
refinement work below, and **experimental** with it.

## Refinements (experimental)

A refinement is a predicate written beside a type, which a solver (Z3) proves
at each use and the compiler then **erases**:

- a refined parameter, `spend b (n where n <= b) = b - n`, which every caller
  must satisfy;
- a postcondition on the result, `withdraw : u64 -> u64 -> u64 where result <=
  balance`, which the body must establish and a caller then knows;
- a refined `data` with one unnamed field, `data Port u16 where it.0 >= 1`,
  with `@voltaic::refine check = Port.parse` above it naming the function
  that checks a value at run time where it enters the program.

A call the solver cannot prove is `VLT0803`, and a predicate outside the
fragment it reasons about is `VLT0801`.

**Refinements are experimental in 3.0.0.** The surface may change or go in a
later release without the notice a stable feature gets, the compiler's own
crates use none of it, and it needs a solver on the machine. Nothing a program
emits depends on a proof: a refinement is erased, and the run-time checks (a
refined `data`'s check function, and `@checked` on a contract) run whatever
the solver said. The cases the suite runs
are `tests/refine/`; the design is `docs/95 - 97 - Refinements.md`, and
`docs/134 - The Invisible Solver.md` section 6 says what experimental means.

`voltaic lean`, which printed a Lean 4 model of a file, is **removed in 3.0**:
every theorem about the model had to be proved by hand. `voltaic build --kani`
still exports refinements as Kani contracts
(`docs/123 - 125 - Verifier Export.md`).

## What inference does, and what it does not

Voltaic infers types, parameter modes and effect rows, and that is what lets a
signature be omitted. What it computes is **what the emitter writes down** — the
output states every type, borrow and lifetime explicitly, which is what keeps
rustc an independent check rather than a rubber stamp.

Deciding whether a program is *well-typed* is not inference's job and stays
rustc's. There is no borrow checker and no exhaustiveness checker here, and
there will not be one. A program inference accepts and rustc rejects is a **bug
in Voltaic**, filed as one — not a mistake on your part.

## User-declared effects

An effect is a `class` whose members take `&Self` or `&mut Self`. Those
members are its operations, and code calls them by their bare names, with no
receiver. A handler is any value of a type with an instance of the class, and
`do h`, then the code indented below it, runs that code under the handler (the
sample's `with h` is the 3.x spelling).

{{#include ../../../examples/effects.vlt.md:2:}}

`voltaic sig` prints what each function needs beside its row, as in
`greet : String -> () ! io needs Log`; a need is never a member of the row. The
Rust passes each one as a generic parameter, `&impl Log`, or `&mut impl Tally`
when an operation takes `&mut Self`, so an operation is a direct call and the
result compiles to the same code as passing the handler by hand. A local
handler is lent in place, so it is still yours after the scope. A call that
nothing handles where no handler can be passed in, such as in `main`, is
`VLT0709`, and so is a function that needs an effect used as a value; a handler
whose type has no effect instance is `VLT0710`. These handlers answer at once.
An operation called with `<-` in a row of a [resumable `do`](#resumable-do)
**suspends** instead: the block stops there as a value, and `resume` continues
it with the answer, once. `docs/114 - 116 - User-Declared Effects.md` and
`docs/125 - 127 - Resumable Do.md` section 9 have the details.

## Async

{{#include ../../../examples/async.vlt.md:2:}}

Rust's async, with no executor supplied. Pick one from crates.io — the same
answer Voltaic gives for every library question. `async` is not written: a
function that awaits (`<-`) a call to an async function of its file is emitted
`async fn`, to a fixed point along a chain of them. `@async` above a signature
marks one that must be async but awaits nothing, and above a binding a block
that is a future value; the attribute never reaches the Rust.

### One function, sync or async

A function whose only `async` comes from the callback it is passed is written
once. Mark each call of the callback with `<-`, write no `async` marker, and
Voltaic emits two copies: `retry`, which takes an `impl Fn` and drops the mark,
and `async fn retry_async`, which takes an `impl AsyncFn` and keeps it as
`.await`. Each call site gets the copy its callback's row asks for, and a call
that reaches the async copy is marked with `<-` too, because Voltaic inserts no
await you did not write.

{{#include ../../../examples/colourless.vlt.md:2:}}

A function that calls itself with its own callback is refused (`VLT0706`): its
async copy would be a recursive `async fn`, which Rust builds only behind
`Box.pin`, and Voltaic inserts no allocation you did not write. A call that
reaches the async copy without `<-` is `VLT0707`, and a function whose
`_async` name is already taken is `VLT0708`. `docs/107 - 109 - Colourless
Async.md` has the details.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 14, *Types, generics, async and traits*.
