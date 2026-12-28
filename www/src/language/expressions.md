# Expressions and operators

The chapter with the most surface in it, and one idea underneath: application
should be cheap to write and cheap to read, so parentheses are for grouping
rather than for calling.

{{#include ../../../examples/expressions.vlt.md:2:}}

*The samples on this page are still written in the 3.x spelling until the examples cross
to Voltaic 4; both spellings build in 4.0's window, and the prose gives the 4.0 one.*

## Parenless calls are canonical everywhere

`f x y` is `f(x, y)`. Not an alternative spelling — the canonical one, which
`voltaic fmt` will produce. Parentheses group; they do not call.

The consequence worth internalising: **an argument extends as far as it can**.
`f g x` is `f(g, x)`, not `f(g(x))`; bracket the call you mean, `f (g x)`. A call
with no arguments is the exception, because its `!` ends it: `escaped!.len!` is
`escaped().len()`, and `assert_eq c.count! 3` passes two arguments.

`$` applies what is on its left to everything on its right, so the last
argument needs no brackets: `twice $ show 7` is `twice (show 7)`. `voltaic fmt`
prints `$` before the last of several arguments when that argument is itself
an application.

## Zero-argument calls

A `!` glued after a name, a path, a `.member` or a closing `)` is a call with no
arguments: `answer!`, `String.new!`, `c.bump!`, `(s.on_click)!`. It ends the
call, so `f! x` at the head of an application is refused as `VLT0172`: write
`(f!) x` to apply the result, or `f x` to pass `x`. A unit variant takes no `!`.
A nullary *constant* is declared `NAME : T = v` and named bare.

## A bare `.name` is resolved by the solver

{{#include ../../../examples/dot_resolution.vlt.md:2:}}

`c.pos` is a field read and `c.depth!` a method call with no arguments. In
Voltaic 4 the `!` says which, so nothing is left for the solver to decide; the
sample's bare `c.depth`, resolved by inference for a method declared in the
program, is the 3.x reading and still builds in the window. `x.f y` is a call
whatever the types are, because a field access takes no arguments.

## Chains, and composition as a lambda

{{#include ../../../examples/dot_chain.vlt.md:2:}}

A line that begins with `.` and is indented deeper than the line above
continues that expression, so a chain breaks across lines and reads top to
bottom. This replaces the pipeline operator `|>`, which is **removed in 3.0**,
as are the composition operators `>>>` and `<<<` (each `VLT0118`): a
composition is a lambda that applies both functions.

{{#include ../../../examples/compose.vlt.md:2:}}

## Casts

{{#include ../../../examples/cast.vlt.md:2:}}

`n as u8` is Rust's `as`. It binds tighter than every binary operator and looser
than unary operators and application. An ascription (`n : u8`) never converts;
a cast is the only place a truncating conversion is written.

## Raw borrows

{{#include ../../../examples/raw_borrow.vlt.md:2:}}

`&raw const place` and `&raw mut place` are Rust's raw borrows. `raw` is
contextual after `&`, so it costs no keyword.

## Operator sections

{{#include ../../../examples/section.vlt.md:2:}}

`(+ 1)` is a closure adding one, and `(10 -)` one subtracting from ten. The open
side may be written `_`, as in `(10 - _)`; `voltaic fmt` prints the shorter
form.

{{#include ../../../examples/short_lambda.vlt.md:2:}}

`(.f)` is a one-argument lambda on its argument's `f`; it is a function value,
not a call, so it takes no `!`. It is a **call**,
`|x| x.f()`, when `f` is a member the program declares or a standard method
(`len`, `to_string`, `clone`, `is_empty`, `iter`, `trim` and the like), and a
**field read**, `|x| x.f`, for any other name. Above, `(.area)` and `(.len)`
call and `(.w)` reads.

## Operator declarations

{{#include ../../../examples/operator.vlt.md:2:}}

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

{{#include ../../../examples/pattern_test.vlt.md:2:}}

`scrutinee is Pattern` is a `bool` wherever a `bool` may stand: bound to a
name, passed as an argument, in a lambda, under `not`, and on either side of
`and` and `or`. It lowers to `matches!(scrutinee, Pattern)`. `is` binds as `==`
does, tighter than `and` and looser than arithmetic, so `1 + 2 is 3` tests the
sum. After `is`, `or` continues the pattern, so a disjunction whose left operand
is a test brackets it: `(x is A) or y > 0`; unbracketed it is `VLT0170`. A
negated test is `not (x is Some _)`.

## `and`, `or`, `not`

Rust's boolean operators are spelled as words at the same precedence: `and` is
`&&`, `or` is `||`, and `not` is prefix `!`, including bitwise not on an integer.
`not` binds as `!` does, tighter than every binary operator, so `not a == b` is
`(not a) == b`. The generated Rust is the same as the symbols'. `!=` and `@!`
attributes are not negations and keep their spelling.

Outside a ladder row the pattern may not bind a name, because there is nowhere
for the name to be in scope: that is `VLT0140`, which says to make the test a
ladder row. In a row it binds, as `describe` shows with `r`; see
[Bindings and control flow](bindings.md).

## Chained comparison

`0 <= i < n` means `0 <= i and i < n`, and the generated Rust says exactly
that. The middle operand is evaluated once. A chain runs one way: one that
changes direction, such as `a < b > c`, or goes through `==` or `!=`, is refused
as `VLT0125`, and the help shows the `and` to write instead.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 5, *Expressions and operators*.
