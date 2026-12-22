# Expressions and operators

The chapter with the most surface in it, and one idea underneath: application
should be cheap to write and cheap to read, so parentheses are for grouping
rather than for calling.

```voltaic
{{#include ../../../examples/expressions.vlt}}
```

## Parenless calls are canonical everywhere

`f x y` is `f(x, y)`. Not an alternative spelling — the canonical one, which
`voltaic fmt` will produce. Parentheses group; they do not call.

The consequence worth internalising: **an argument extends as far as it can**.
`escaped ().len ()` reads as `escaped(().len())`, not as
`escaped().len()`. Bracket the call you mean: `(escaped ()).len ()`.

`$` applies what is on its left to everything on its right, so the last
argument needs no brackets: `twice $ show 7` is `twice (show 7)`. `voltaic fmt`
prints `$` before the last of several arguments when that argument is itself
an application.

## Zero-argument calls

A nullary function is declared `name : ReturnType` and called as `name`. A
signature of `: () -> T` declares a function taking *unit*, which is a
different thing — and is the mistake to expect if you come from Rust.

## A bare `.name` is resolved by the solver

```voltaic
{{#include ../../../examples/dot_resolution.vlt}}
```

`c.pos` is a field read and `c.depth` is a nullary method call, and **nothing
syntactic separates them** — inference decides. `x.f y` needs no help, because a
field access takes no arguments and so the form is a call whatever the types
are; `x.f` is the ambiguous one.

Choosing between the two takes type knowledge, and inference has it.

One limit worth knowing: this resolves for a method **declared in your
program**. For a `std` method, write the `()` — `s.len ()` — which needs no
solver at all.

## Chains, and composition as a lambda

```voltaic
{{#include ../../../examples/dot_chain.vlt}}
```

A line that begins with `.` and is indented deeper than the line above
continues that expression, so a chain breaks across lines and reads top to
bottom. This replaces the pipeline operator `|>`, which is **removed in 3.0**,
as are the composition operators `>>>` and `<<<` (each `VLT0118`): a
composition is a lambda that applies both functions.

```voltaic
{{#include ../../../examples/compose.vlt}}
```

## Casts

```voltaic
{{#include ../../../examples/cast.vlt}}
```

`n as u8` is Rust's `as`. It binds tighter than every binary operator and looser
than unary operators and application. An ascription (`n : u8`) never converts;
a cast is the only place a truncating conversion is written.

## Raw borrows

```voltaic
{{#include ../../../examples/raw_borrow.vlt}}
```

`&raw const place` and `&raw mut place` are Rust's raw borrows. `raw` is
contextual after `&`, so it costs no keyword.

## Operator sections

```voltaic
{{#include ../../../examples/section.vlt}}
```

`(+ 1)` is a closure adding one, and `(10 -)` one subtracting from ten. The open
side may be written `_`, as in `(10 - _)`; `voltaic fmt` prints the shorter
form.

```voltaic
{{#include ../../../examples/short_lambda.vlt}}
```

`(.f)` is a one-argument lambda on its argument's `f`. It is a **call**,
`|x| x.f()`, when `f` is a member the program declares or a standard method
(`len`, `to_string`, `clone`, `is_empty`, `iter`, `trim` and the like), and a
**field read**, `|x| x.f`, for any other name. Above, `(.area)` and `(.len)`
call and `(.w)` reads.

## Operator declarations

```voltaic
{{#include ../../../examples/operator.vlt}}
```

`infixl 6 <+> = merge` gives an **existing** function a spelling and a fixity,
so `a <+> b` is `merge(a, b)`. Nothing is declared and nothing is renamed — no
item is emitted — which is what keeps go-to-definition pointing somewhere real.

The spelling set is **closed**: twelve `<` · *char* · `>` forms, which is what
keeps the lexer static. An undeclared use is `VLT0123`. Precedence is Haskell's
0–9, mapped so every user operator binds looser than arithmetic, and `infix` is
non-associative by diagnostic (`VLT0125`) because a Pratt loop's binding powers
can only group one way.

A Haskell-style *definition* stays out of reach: no Rust function can be named
`<+>`, and inventing one would be a fabricated API.

## `is`: a pattern test is a value

```voltaic
{{#include ../../../examples/pattern_test.vlt}}
```

`scrutinee is Pattern` is a `bool` wherever a `bool` may stand: bound to a
name, passed as an argument, in a lambda, under `!`, and on either side of `&&`
and `||`. It lowers to `matches!(scrutinee, Pattern)`. `is` binds as `==` does,
tighter than `&&` and looser than arithmetic, so `1 + 2 is 3` tests the sum.

Outside a ladder row the pattern may not bind a name, because there is nowhere
for the name to be in scope: that is `VLT0140`, which says to make the test a
ladder row. In a row it binds, as `describe` shows with `r`; see
[Bindings and control flow](bindings.md).

## Chained comparison

`0 <= i < n` means `0 <= i && i < n`, and the generated Rust says exactly that.
The middle operand is evaluated once. A chain runs one way: one that changes
direction, such as `a < b > c`, or goes through `==` or `!=`, is refused as
`VLT0125`, and the help shows the `&&` to write instead.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 5, *Expressions and operators*.
