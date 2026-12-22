# Types, generics, async and traits

All four are Rust's, spelled for the off-side rule. Voltaic adds no type
system of its own: what it infers, it writes into the generated Rust, and
rustc checks it.

```voltaic
{{#include ../../../examples/generic.vlt}}
```

## Type expressions

Rust's types: paths, references, tuples, slices, `impl Trait`, `dyn Trait`.
Type arguments are **juxtaposed**, `Vec i32` and `Result u8 String`, with
brackets for a nested application, `Option (Vec u8)`;
[Data declarations](data.md#type-arguments-by-juxtaposition) has the example.
Written in signatures after `:` and between `->`s. A function type nested
inside another type is written as Rust writes it, `impl Fn(A) -> B` or
`Box (dyn Fn(A) -> B)`: a Voltaic arrow there, as in `Vec (u8 -> u8)`, is
`VLT0136`.

```voltaic
{{#include ../../../examples/ascription.vlt}}
```

Ascription pins a type at an expression. The parenthesis in
`(Box::new h) : T` is load-bearing in the *source* — it ascribes the call
rather than `h` — and is not needed in the output.

## Function pointers

`fn(A) -> B` is Rust's function pointer type, written as Rust writes it. In a
record field or a constructor's argument it needs no parentheses, and a field
holding one is called by bracketing the field: `(op.f) x`. Unbracketed,
`op.f x` is the method call `op.f(x)`.

```voltaic
{{#include ../../../examples/function_pointer.vlt}}
```

## `where`, in its other role

In a signature, `where` carries Rust's predicates verbatim:
`where I::IntoIter: Clone`. Position is what distinguishes this from the
local-definition `where` of [Functions](functions.md), and the two cannot
appear in the same place.

## `given` — the verbatim generic list

```voltaic
{{#include ../../../examples/binder.vlt}}
```

Normally the generic list is **synthesised**: a lowercase type name is a type
variable, and the list is the order of first appearance. That covers every
signature in every other example here, and it is still the default.

`given <…>` is the hatch for the shapes synthesis cannot reach —
`given <const N: usize> [u8; N] -> u8`, `given <T: ?Sized>`,
`given <U: From<T>, T>` where the declaration order is not the appearance
order. The clause is Rust's own parameter list, verbatim, so every present and
future Rust binder form is reachable and nothing can drift.

The rule is **all or nothing per signature**: a signature carrying `given` gets
no synthesised generic list, no `=>` bounds and no type rewrite, so its
lowercase atoms are ordinary verbatim Rust types. That is what makes the `N` in
`[u8; N]` the one the author declared.

## Classes and instances

```voltaic
{{#include ../../../examples/class.vlt}}
```

`class` is `trait`. A Voltaic class has **no `instance` header**: a member is
written under its `data`, in a block headed by the class's name (`Shape`, then
`area = side * side` indented beneath it), or as an equation whose **receiver
pattern** names the type, `area (s Square) = …`. A member with no receiver is
written the way it is called, `Counter::start n = …`. The same notation serves an inherent block, with an
associated constant or type owned by its type: `const SIDES Square : u32 = 4`,
`type Item Square = f64`. The old `instance C T` header for a Voltaic class or an
inherent block is `VLT0118`, and `voltaic migrate --headers` removes it.

The header stays where nothing else can say what it says: a trait named by path
such as `std::fmt::Display`, a `* -> *` class such as `Monad`, a class with more
than one parameter, `unsafe instance`, and a constrained or attributed block. A
member whose body does not settle its type is `VLT0128`, *"cannot infer a
signature"*; see [Functions](functions.md).

In a class declaration a method's receiver is written as its type, `Self`,
`&Self` or `&mut Self`, which lower to `self`, `&self` and `&mut self`. Only the
first parameter is a receiver.

```voltaic
{{#include ../../../examples/class_self_receiver.vlt}}
```

## Specialised classes

```voltaic
{{#include ../../../examples/specialised.vlt}}
```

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
`crates/voltaic-cli/tests/run/resumable_do.vlt` is a program that runs, and
`docs/125 - 127 - Resumable Do.md` is the design.

## Units of measure

```voltaic
{{#include ../../../examples/units.vlt}}
```

`unit m` declares a unit and `unit N = kg·m/s²` derives one. A quantity is a
number and its unit, `9.81 m/s²`, and a type puts the unit after its number
type, `f64 m/s`. A unit is written without spaces, so `x / s` is still
division. Each unit becomes a `#[repr(transparent)]` newtype with the operator
impls the file needs, so seconds passed where metres belong is a rustc error on
your line, and the compiled code is plain `f64` arithmetic.

The same program in ASCII, which means the same thing and generates the same
Rust:

```voltaic
{{#include ../../../examples/units_ascii.vlt}}
```

`voltaic fmt` keeps whichever spelling you wrote. The design, including how a
unit's Rust name is chosen, is `docs/104 - 106 - Units of Measure.md`.

## Ranged integers

```voltaic
{{#include ../../../examples/ranged.vlt}}
```

`data Percent = 0..=100` is a newtype over the smallest integer that holds the
range, here `u8`; a type after the range, as in `data Port = 1..=65535 u16`,
picks it instead. A literal is checked against the range where you write it, so
`p : Percent = 150` is an error on your line. Any other value goes through
`Percent::new`, which returns `None` outside the range, and `get` reads the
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
  with `@voltaic::refine check = Port::parse` above it naming the function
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
`with h`, then the code indented below it, runs that code under the handler.

```voltaic
{{#include ../../../examples/effects.vlt}}
```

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

```voltaic
{{#include ../../../examples/async.vlt}}
```

`async` and `await` as Rust's, with no executor supplied. Pick one from
crates.io — the same answer Voltaic gives for every library question.

### One function, sync or async

A function whose only `async` comes from the callback it is passed is written
once. Mark each call of the callback with `<-`, write no `async` marker, and
Voltaic emits two copies: `retry`, which takes an `impl Fn` and drops the mark,
and `async fn retry_async`, which takes an `impl AsyncFn` and keeps it as
`.await`. Each call site gets the copy its callback's row asks for, and a call
that reaches the async copy is marked with `<-` too, because Voltaic inserts no
await you did not write.

```voltaic
{{#include ../../../examples/colourless.vlt}}
```

A function that calls itself with its own callback is refused (`VLT0706`): its
async copy would be a recursive `async fn`, which Rust builds only behind
`Box::pin`, and Voltaic inserts no allocation you did not write. A call that
reaches the async copy without `<-` is `VLT0707`, and a function whose
`_async` name is already taken is `VLT0708`. `docs/107 - 109 - Colourless
Async.md` has the details.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 14, *Types, generics, async and traits*.
