# Sections

A section is an operator with one operand supplied: `(+ 1)` supplies the right operand and
`(10 -)` the left. `(.name)` with a `)` right after the name selects a field. The program
prints a sum or a count per case, so a section with its operands the wrong way round
prints the wrong number. [Doc 18 §4](<../docs/18 - Haskell.md>) specifies sections.

A comparison section lowers to the method form, `|x| x.gt(&1)`, because an adaptor hands
its closure a reference and `&i32 > 1` does not compile. `(- 1)` is negation, never a
section.

```voltaic
data User
  name &'static str
  age  u32

main : ()
main =
  -- A right section: the operator's right operand is supplied.
  println! \-> "{(((1 .. 4).map (+ 1)).sum () : i32)}"

  -- A left section, new in doc 18 §4. `(10 -)` is what doc 03 §5.4 could not
  -- spell: with only right sections, subtracting *from* a value had no
  -- section form at all.
  -- Bound rather than interpolated so the `( «int» - )` run stays visible
  -- to `construct_coverage` — see the note in `examples/expressions.vlt.md`.
  flipped = ((1..4).map (10 -)).sum () : i32
  println! \-> "{flipped}"

  -- A comparison, which lowers to the **method** form because an adaptor
  -- hands its closure a reference and `&i32 > 1` does not compile.
  println! \-> "{(((1 .. 4).filter (> 1)).count () : usize)}"

  -- And flipped: `(1 <)` is the same predicate, so doc 18 §4 gives it the
  -- same lowering.
  println! \-> "{(((1 .. 4).filter (1 <)).count () : usize)}"

  -- A field selector, as in GHC's record dot.
  u = User {
    name = "a",
    age = 30,
  }
  println! \-> "{((((Some u).into_iter ()).map (.age)).sum () : u32)}"

  -- A field selector beside a method, in one expression — plan 57 §3 case 3,
  -- and the distinction `(.name)` carries now that a bare `.name` is a
  -- *method*: a `)` immediately after the name selects a field.
  --
  -- `map (|> len)` wrote the second stage until plan 57 retired `(|> name)`,
  -- because a bare `.len` lowers to the same closure. The lambda is what an
  -- *argument* position wants, since `.` after an expression is field access
  -- and `map .len` would read as `map.len` — so the replacement costs one
  -- construct here, which §10 records.
  v = User {
    name = "bb",
    age = 2,
  }
  names = (Some v).into_iter ().map (.name)
  println! \-> "{(((names).map (\t -> .len t)).sum () : usize)}"

  -- `(- 1)` is negation, always. Doc 18 §4 declines the subtraction section,
  -- which retires doc 03 decision 50's adjacency rule.
  println! \-> "{(-1)}"
  ()
```
