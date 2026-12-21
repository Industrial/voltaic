# Functions

```voltaic
{{#include ../../../examples/application.vlt}}
```

## Signature, then definition — and the signature is optional

```voltaic
{{#include ../../../examples/inferred.vlt}}
```

`name : A -> B` then `name a =`. The signature is **optional**: omit it and the
judgement is inferred, which `voltaic sig` prints back to you —

```text
scaled : u64 -> u64 @ n shared
doubled : u64 -> u64 @ n owned
main : () ! io
```

— with the parameter modes after `@` and the effect row after `!`.

What decides whether you may omit one is **inferability, not visibility**: an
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

A **method** is a receiver pattern, with no `instance` header: `current (self
Counter) = self.value` is an inherent method, and `Counter::start n = …` is an
associated function with no receiver. The receiver's mode may be left to
inference, which writes `fn current(&self) -> u32`. A member of a *class* takes
its signature from the class declaration; the equation is attached to the class
by its name and receiver type, and the header that used to say so is gone
(`VLT0118`; `voltaic migrate --headers` removes it). Where the class is in
another file, the parser reads it through the class's sidecar. A member whose
body does not settle its type is `VLT0128`.

## Multi-clause definitions

A function may be defined by several clauses whose patterns select between
them, which is the form that makes a recursive definition read as its own base
case plus its step.

## `where` — local definitions

```voltaic
{{#include ../../../examples/wheres.vlt}}
```

`where` after a body introduces definitions local to that body. This is the
construct that flattens nesting: a helper used twice goes below the thing that
uses it, at one level of indentation, rather than above it at the top level or
inside it as a closure.

`where` has a **second, unrelated role** in a signature, where it carries
Rust's own predicates verbatim. The two are told apart by position, which is
the kind of overload the surface design admits only when the positions cannot
collide.

## Method calls

```voltaic
{{#include ../../../examples/receiver_first.vlt}}
```

`x.f y` is `f(x, y)` — **the receiver first** — so a chain reads left to right
and needs no pipeline operator (`|>`, `>>>` and `<<<` are removed in 3.0 and
are `VLT0118`; write a lambda). Three forms, and position decides
which: `recv.name` with nothing after it is a **field read**; `recv.name args`
is a method call; `recv.name ()` is a method call taking **no** arguments, the
parentheses being the whole difference from the field read, since `h.items.len`
would select a field called `len`.

Zero-argument links chain with nothing between them —
`h.items.len ().count_ones ()`. A link that *carries* arguments needs its
receiver bracketed, because `(g x).y` is a legitimate expression and there is
nothing type-free to decline: `((h.items.iter ()).map (\n -> *n * 2)).collect ()`.

A `.` in **head** position is still a call with the receiver **last**, so
`.len xs` and `.insert k v m` remain live. Generation 2 inverted the postfix `.`
and left the prefix form alone: generation 1 chose receiver-last because it was
the only way to make partial application and pipelines share a spelling
*without types*, and inference removed that constraint.

A function whose first parameter is the type it is declared beside can be
written under that type instead. In a brace-free `data` block a member names
the fields as bare names, and `self` is inserted for it; the Rust is the same as
the receiver equation beside it.

```voltaic
{{#include ../../../examples/members_under_type.vlt}}
```

The receiver equation spelling, which stays for a type declared elsewhere:

```voltaic
{{#include ../../../examples/members_receiver_twin.vlt}}
```

A library names its own members, so a member may be named after a Voltaic
keyword: after `.` and after `::` only a name can stand, and any keyword is
read as one there.

```voltaic
{{#include ../../../examples/keyword_members.vlt}}
```

A member or path segment that Rust reserves is written as Rust's raw
identifier, so `e.type ()` reaches rustc as `e.r#type()`. So is every name a
program *defines* that Rust reserves and Voltaic does not: a function, a
parameter, a field, a method or a module called `match`, `ref` or `struct`
reaches rustc as `r#match`, `r#ref` or `r#struct`. A Voltaic keyword as a
*bare* name, such as a binder called `of`, is still refused.

## The receiver in a signature

```voltaic
{{#include ../../../examples/receiver.vlt}}
```

`self` in a signature is the receiver **wherever in the signature it is
written**, and the borrow prefix on the marker chooses between Rust's three
forms — `self`, `&self`, `&mut self`. Omit the signature and the mode is
inferred instead.

## Receiver patterns

```voltaic
{{#include ../../../examples/receiver_patterns.vlt}}
```

A method is an equation whose first parameter is a receiver pattern,
`area (s Square) = …`, attached to a class by its name and receiver type, or
inherent when no class declares it. `Counter::start n = …` is the associated
function with no receiver. Called as `.area s`, the receiver last.

## Inferred borrows

```voltaic
{{#include ../../../examples/borrows.vlt}}
```

An unsigned private function takes `&T` for a parameter it only reads, and its
call sites borrow; a parameter that moves into a callee stays owned. You write
neither `&` nor a mode. `voltaic sig` prints what was inferred, and an editor's
inlay hints show it in place. Writing `&` yourself stays valid.

## Currying

```voltaic
{{#include ../../../examples/currying.vlt}}
```

An under-applied call is a closure, and the signature's arrows state the arity:
`add 1` is one argument short of two, so it lowers to a closure of the rest.
`add 1 2` is saturated and stays a single call — full application is not
currying and does not pay for it.

## Closures

`\x -> e` is a closure. A parameter is a **bare name** — not a pattern and not
an annotated binding — which is worth knowing because the Rust you are
translating from often annotates its closure parameters for inference.

## Short lambdas

An operator section may name its argument with `_`: `xs.map (_ + 1)` is
`|x| x + 1` and `xs.map (10 - _)` is `|x| 10 - x`.

`(.f)` is a one-argument lambda that reads `f` off its argument. When `f` is a
member the program declares or a standard method (`len`, `to_string`, `clone`,
`is_empty`, `iter`, `trim` and the like) it calls it, so `xs.map (.to_string)`
is `|x| x.to_string()`; any other name stays a field read, so `ps.map (.x)` is
`|p| p.x`.

## Default arguments remain declined

Labelled arguments exist; defaults do not. The reasoning is in
[Declined and unreachable](../reference/declined.md).

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 8, *Functions*.
