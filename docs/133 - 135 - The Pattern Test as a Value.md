# 133 — Plan 135: The pattern test as a value

Industrial/voltaic#595. `scrutinee is Pattern` was a form of the ladder condition and of
nothing else, so `ready = head is Some _ && armed` stopped at the `is` with `VLT0101`
*"expected a line break after the statement"*. The same test written as a ladder bound to
the name worked. It is now an ordinary `bool` expression.

## 1. The owner's ruling (2026-12-20)

| | Ruling | Where it lands |
|---|---|---|
| Q1 | `e is P` is a `bool` wherever a `bool` may stand: a binding's value, a lambda's body, under `!(…)`, an operand of `&&` and `\|\|`, an argument, inside brackets | §2 |
| Q2 | It lowers to `matches!(e, P)` | §3 |
| Q3 | Outside a ladder condition the pattern may not bind a name; a binder is a diagnostic that says to use a ladder | §4 |
| Q4 | `is` has the precedence of `==`: tighter than `&&`, looser than arithmetic | §2 |
| Q5 | A ladder condition keeps what it had, bindings included | §5 |

## 2. The surface

`crates/voltaic-parser/vlt/expr.vlt.md`, in `parse_expr`'s operator loop. After an operand, the
keyword `is` at a binding power of 11 — `BinaryOp::Eq`'s, held as `IS_POWER` — takes the
pattern that follows and makes an `Expr::Is { inner, pattern, span }`
(`crates/voltaic-ast/vlt/expr.vlt.md`). So:

- `a + b is 3` tests the sum, and `x is Some _ && y` is a conjunction whose left operand is
  the test;
- `x is A == y is B` reads left to right like any run of power 11, which is
  `((x is A) == y) is B`. Bracket the second test — `x is A == (y is B)` — as
  `crates/voltaic-cli/tests/run/is_expression.vlt.md` does;
- as an argument or under `!` the test is bracketed, `f (x is None)` and `!(x is None)`,
  because application and prefix operators bind tighter than every infix.

The pattern is read by `pattern_test`, the reader a ladder row uses, so it is the whole run
after `is`: constructor arguments, ranges, `or` and `|` alternatives, `@`. A `|` after the
pattern therefore continues the pattern and is never a bit-or of the test's `bool`; write
`(x is A) | flag` for that.

The formatter prints the node as `{inner} is {pattern}` at power 11
(`crates/voltaic-fmt/vlt/expr_text.vlt.md`) and keeps the brackets a tighter context needs.
The tree-sitter grammar reads the tail as `is_test`, one more part of its flat expression
run, with a right-associative pattern run so that `Some 3` stays one pattern;
`tree-sitter-voltaic/test/corpus/is_test.txt` pins both that and the ladder row.

## 3. The lowering

`crates/voltaic-emit/vlt/expr.vlt.md` writes `matches!(e, P)`, with the scrutinee's own
brackets dropped and the pattern lowered by the emitter's `pattern_text`, which is the
ladder's. A bracketed test, `!(x is None)`, is emitted without its brackets —
`!matches!(x, None)` — because the macro call is already one operand.

`matches!` reads its scrutinee as a place and a pattern without binders moves nothing out
of it, so the passes that track how a value is used read the scrutinee as *lent*:
`crates/voltaic-driver/vlt/linear.vlt.md` does not count it as consuming a `@linear` value,
and `crates/voltaic-lattice/vlt/infer_mode.vlt.md` does not count it as an escape. Lattice
types the node as `bool` (`generate.vlt`) and every other walk visits the scrutinee as it
visits a bracketed expression's inside.

## 4. No binders outside a ladder — `VLT0140`

A test used as a value has no body in which a bound name would be in scope, and
`matches!` would discard it. The parser reports `VLT0140`, *pattern test binds*, naming the
binders, with a help that says to make the test a ladder condition or to write `_`.
`crates/voltaic-cli/tests/ui/pattern_test_binds.vlt.md` is the fixture.

A binder is a name the pattern would introduce: a lower-case name with no `::`, the name
before an `@`, a `ref` name, a record field written without its own pattern. An upper-case
name or a path is a constructor or a constant — `None`, `Shape::Dot`, `MAX` — and is not
one, which is the reading the emitter and rustc already give it.

The check is made where the node is built, and it is the only thing that separates the two
positions. Nothing else was added to the ladder for it: see §5.

## 5. The ladder is unchanged

`condition_operand` (`crates/voltaic-parser/vlt/block.vlt.md`) parses its operand at
`ABOVE_AND_AND` as before. Since `is` now belongs to the expression, that parse returns an
`Expr::Is`; the operand takes it apart into the `ConditionOperand::Pattern` it has always
built, and withdraws the `VLT0140` raised for that one pattern. The syntax tree a ladder
produces is therefore what it was, and so are the `match` and `if let` it lowers to, the
let-chain rule that a condition holding a test joins with `&&` only, and the binders a row
brings into scope for its body.

A test that is *inside* a row's condition rather than the condition's operand — under
`!(…)`, in an argument — is a value like any other and may not bind.

## 6. The seed

No compiler source uses the new form, so `seed/voltaic-g2.wasm` reads every `.vlt` in the
tree as it did and needs no refresh for this row.
