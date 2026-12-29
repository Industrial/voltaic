# Functions

{{#include ../../../examples/application.vlt.md:2:}}

*The samples on this page are still written in the 3.x spelling until the examples cross
to Voltaic 4; both spellings build in 4.0's window, and the prose gives the 4.0 one.*

## Signature, then definition — and the signature is optional

{{#include ../../../examples/inferred.vlt.md:2:}}

`name : A -> B` then `name a =`. The signature is **optional**: omit it and the
judgement is inferred, which `voltaic sig` prints back to you —

```text
scaled : u64 -> u64 @ n shared
doubled : u64 -> u64 @ n owned
main : () ! io
```

— with the parameter modes after `@` and the effect row after `!`. A position
inference left undecided prints as `_`, with a note on stderr saying how many
there are. An editor shows the same judgement as inlay hints beside the code,
which is the usual way to read a type nobody wrote.

What decides whether you may omit one is **inferability, not visibility**: a
`pub` definition needs no signature either, so long as inference can reach
a type. Each unsigned definition has to reach a *written* type somewhere. Above,
`scaled` is annotated, so `doubled` learns `u64 -> u64` from the call alone and
`quadrupled` learns it from `doubled`. A definition that reaches no written type
anywhere is `VLT0128`, *"cannot infer a signature"* — not a gap, because rustc
needs an annotation to break the same cycle.

A signature may also be written **in part**. A `_` in a parameter or the result is a hole
that inference fills from the body, and the generated Rust states the type it found:

```voltaic ignore
both : u32 -> Eff u32 _ _
both n = and_then (load n) save
```

If `load` and `save` both return `Eff u32 String Db`, `voltaic sig` prints
`both : u32 -> Eff<u32, String, Db>`. This is how a function returning a
many-parameter type, an effect with its error and its requirements, names only the
part its author cares about. A hole the body does not settle is `VLT0168`. Two effects
that disagree are rustc's to report: Voltaic writes the type that does unify and rustc
names the mismatch.

A **method** is written under its type, where the receiver is implicit and the
fields are in scope by name, or as an equation with a **receiver pattern**:
`current (c Counter) = c.value` is an inherent method, and
`Counter.start n = …` is an associated function with no receiver. Both are
shown under [Members under their type](#members-under-their-type) and [Receiver
patterns](#receiver-patterns) below. The receiver's mode may be left
to inference, which writes `fn current(&self) -> u32`. It is `&mut Self` where the
body assigns to a field, calls a member that needs `&mut Self`, or calls a method
the standard library declares with `&mut self` (`push`, `insert`, `clear`, `sort`,
`iter_mut`, …) on a field whose declared type is `Vec`, `String`, `VecDeque`,
`HashMap`, `BTreeMap`, `HashSet`, `BTreeSet`, `BinaryHeap` or `Option`; a member
that only reads stays `&Self`. For anything else that needs it, write `&mut Self`
in the signature. A member of a *class* takes
its signature from the class declaration. An instance is a block headed by the
class's name, written under the type it is for: a `Display` block under
`data Square` is `impl Display for Square`, with no `instance` keyword (the 3.x
`instance` header still builds in the window, and `voltaic migrate` moves it
under its type). Where the class is in
another file, the parser reads it through the class's sidecar. A member whose
body does not settle its type is `VLT0128`.

## Multi-clause definitions

A function may be defined by several clauses whose patterns select between
them, which is the form that makes a recursive definition read as its own base
case plus its step.

## `where` — local definitions

{{#include ../../../examples/wheres.vlt.md:2:}}

`where` after a body introduces definitions local to that body. This is the
construct that flattens nesting: a helper used twice goes below the thing that
uses it, at one level of indentation, rather than above it at the top level or
inside it as a closure.

`where` has a **second, unrelated role** in a signature, where it carries
Rust's own predicates verbatim. The two are told apart by position, which is
the kind of overload the surface design admits only when the positions cannot
collide.

## Method calls

{{#include ../../../examples/receiver_first.vlt.md:2:}}

`x.f y` is `x.f(y)`, **the receiver first**, so a chain reads left to right
and needs no pipeline operator (`|>`, `>>>` and `<<<` are removed in 3.0 and
are `VLT0118`; write a lambda). Three forms: `recv.name` with nothing after it
is a **field read**; `recv.name args` is a method call; `recv.name!` is a method
call taking **no** arguments, the `!` being the whole difference from the field
read, since `h.items.len` would select a field called `len`.

Zero-argument links chain with nothing between them —
`h.items.len!.count_ones!`. A link that *carries* arguments needs its
receiver bracketed, because `(g x).y` is a legitimate expression and there is
nothing type-free to decline: `(h.items.iter!.map (n -> *n * 2)).collect!`. A
deeper line that begins with `.name` continues the whole chain, which is the
usual way to write a long one.

A `.` in **head** position is still a call with the receiver **last**, so
`.len xs` and `.insert k v m` remain live.

## Members under their type

A function whose first parameter is the type it is declared beside is written
under that type. In a `data` block a member names the fields as bare names and
the **receiver is implicit**: there is nothing to write for it, and a member
that assigns a field (`value += 1`) takes `&mut self` in the Rust.

{{#include ../../../examples/members_under_type.vlt.md:2:}}

`self` is **removed in 3.0**. It is `VLT0118` everywhere but an `import`
(`import std.fmt.{self, Write}`) and a `self.` path, and `voltaic migrate`
respells it: a signature writes the receiver as its type, and a body that needs
to name the whole receiver calls it `it`. `voltaic migrate --members` then moves
a receiver equation under its type. The file below is what that pass wrote from
the receiver-equation twin of the program above, and the two build to the same
Rust:

{{#include ../../../examples/members_receiver_twin.vlt.md:2:}}

A library names its own members, so a member may be named after a Voltaic
keyword: after `.` only a name can stand, and any keyword is read as one there.
A member, local or parameter inside a member may not reuse a field's name, nor
`it`: that is `VLT0302`, so a bare name in a member means one thing.

{{#include ../../../examples/keyword_members.vlt.md:2:}}

A member or path segment that Rust reserves is written as Rust's raw
identifier, so `e.type!` reaches rustc as `e.r#type()`. So is every name a
program *defines* that Rust reserves and Voltaic does not: a function, a
parameter, a field, a method or a module called `match`, `ref` or `struct`
reaches rustc as `r#match`, `r#ref` or `r#struct`. A Voltaic keyword as a
*bare* name, such as a binder called `of`, is still refused.

## The receiver in a signature

{{#include ../../../examples/receiver.vlt.md:2:}}

In a signature the receiver is written as its **type**, in the first position:
`Self`, `&Self`, `&mut Self` or `mut Self`, which become Rust's `self`, `&self`,
`&mut self` and `mut self`. In a `class`, a signature whose first position is not one of
those has no receiver, so it declares an associated function. Under a `data`
block the receiver may be left out of the signature altogether
(`plus : u32 -> u32`), and with no signature the mode is inferred.

## Receiver patterns

{{#include ../../../examples/receiver_patterns.vlt.md:2:}}

A method may also be an equation whose first parameter is a receiver pattern,
`area (s Square) = …`, attached to a class by its name and receiver type, or
inherent when no class declares it. This is the spelling for a type declared in
another file. `Counter.start n = …` is the associated function with no
receiver. Called as `s.area!`, or as `.area s` with the receiver last.

## Inferred borrows

{{#include ../../../examples/borrows.vlt.md:2:}}

An unsigned private function takes `&T` for a parameter it only reads, and its
call sites borrow; a parameter that moves into a callee stays owned. At a call,
an argument is written bare and the compiler writes `&` or `&mut` from the
callee's parameter type: `head ys` to `head : &[i64] -> i64` is `head(&ys)`, for
a function of the file, one a sibling publishes in its sidecar, or a
dependency's imported signature. `&` stays in types. `voltaic sig` prints what
was inferred, and an editor's inlay hints show it in place. Writing `&x` yourself
stays valid, and is still needed at a call Voltaic has no signature for, where
rustc's `E0308` is mapped back with *"write `&xs`"*.

## `mut`, `move`, `async` and `const` are inferred

A binding is `mut` in the Rust when something mutates it: an assignment, a
compound assignment, a write through a field or index, a `&mut` borrow, or a
method taking `&mut self`, closures included. A closure is `move` where it
escapes the frame that owns a capture: returned, or passed to
`std.thread.spawn` or a `'static` parameter. A function that awaits (`<-`) an
async function of its file is `async`; one that must be async but awaits
nothing takes `@async` above its signature. A private, pure, total function on
primitives is emitted `const fn`, and a module-scope value `NAME : T = v` is a
`const`. None of the four is written; where Voltaic cannot see what it needs
(a method's receiver, a callee that keeps a closure), rustc's error comes back
with a help naming `x@unique` or `x@owned`.

## Saying the mode at a use

{{#include ../../../examples/modes.vlt.md:2:}}

A mode name glued to an operand with `@` states how that one use passes it:
`a@shared` is `&a`, `a@unique` is `&mut a`, `a@owned` passes `a` by value, and
`a@clone` is `a.clone()`. `@clone` is the only way a clone reaches the generated
Rust: Voltaic never inserts one, and when no assignment of modes satisfies every
use the answer is a diagnostic. A spaced `x @ p` is still a binding pattern.

## Currying

{{#include ../../../examples/currying.vlt.md:2:}}

An under-applied call is a closure, and the signature's arrows state the arity:
`add 1` is one argument short of two, so it lowers to a closure of the rest.
`add 1 2` is saturated and stays a single call — full application is not
currying and does not pay for it.

## Closures

`x -> e` is a closure, and `-> e` one with no parameters. It stands unbracketed
at the start of an expression slot, after `(`, `[`, `,`, `=`, `$`, `->`, `else`
or `move`, or at the start of a line, so a closure passed as an argument is
bracketed: `xs.map (x -> x * 2)`, `spawn $ -> work 1`. A parameter is a **bare
name** — not a pattern — and a typed one is bracketed with its type,
`(c : char) -> c.is_ascii!`. `xs.map x -> x * 2`, an unbracketed typed
parameter, and a constructor as a parameter are each `VLT0171`. A function
*type* is an arrow too: `(i32 -> i32)` is `impl Fn(i32) -> i32` as a parameter
or a result and a `fn` pointer in a field or a variant; `fn (…)`, `dyn (…)` and
`impl FnMut (…)` say which.

## Short lambdas

An operator section may name its argument with `_`: `xs.map (_ + 1)` is
`|x| x + 1` and `xs.map (10 - _)` is `|x| 10 - x`.

`(.f)` is a one-argument lambda that reads `f` off its argument. When `f` is a
member the program declares or a standard method (`len`, `to_string`, `clone`,
`is_empty`, `iter`, `trim` and the like) it calls it, so `xs.map (.to_string)`
is `|x| x.to_string()`; any other name stays a field read, so `ps.map (.x)` is
`|p| p.x`.

[Expressions and operators](expressions.md#operator-sections) has the example.

## Labelled arguments

Given `transfer from to amount = …`, the call
`transfer from: a to: b amount: 10` is `transfer a b 10`. A label is a
parameter's name glued to a `:`; it is checked against the definition and then
erased, so the Rust is the plain positional call. Labels follow the declared
order, any subset may be written, and a partial application is labelled the
same way. A label that names the wrong parameter, comes out of order, or labels
a function Voltaic cannot see (a method, a macro, a path, or a function from
another file) is `VLT0137`. The spaced `e : T` is still a type ascription.

{{#include ../../../examples/labels.vlt.md:2:}}

## Default arguments remain declined

Labelled arguments exist; defaults do not. The reasoning is in
[Declined and unreachable](../reference/declined.md).

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 8, *Functions*.
