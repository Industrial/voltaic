# Calling macros

The program defines a macro of its own in an inline `rust` block, since a macro is defined
in Rust, and calls it from Voltaic. The block comes first because `macro_rules!` is
textually scoped. Voltaic knows nothing about `loud!` and passes its argument through.
[Doc 58](<../docs/58 - 64 - Macro Invocation.md>) is the design.

```voltaic
rust """
  macro_rules! loud {{
      ($e:expr) => {{{{
          let __v = $e;
          __v + 1
      }}}};
  }}
"""
```

A macro is called the way a function is: its name, then its arguments by juxtaposition,
and the compiler writes the `!`; layout closes a multi-line argument, and a macro with no
arguments is `name!`, as a call with none is. A string literal passed to a macro is a
format string, with Voltaic's interpolation spliced into it, and `assert` on a comparison
becomes `assert_eq!`. A `rust` expression with an indented body is the hatch for input that
is not a Voltaic expression at all. [Doc 139 §7](<../docs/139 - Voltaic 4 Tokens.md>) is the
4.0 spelling.

```voltaic
main =
  a = 1
  b = 2

  -- One argument, and Voltaic's own interpolation splices it: this reaches Rust
  -- as `println!("{} {}", a, b)`, two arguments where the author wrote one.
  -- That is why the commonest macros take exactly one here — plan 64 §1.3.
  print "{a} {b}"

  -- **A capability the language did not have.** `eprint "x"` used to emit
  -- `eprint("x")`, a call to a function no program defines, so there was no
  -- way to write to stderr at all and a diagnostic-emitting program could not
  -- exist. It needs no special case — it arrives by the general path.
  eprintln "to stderr: {a}"

  -- A string literal reaching a macro is a **format string**, so a brace the
  -- author wrote is doubled: `{{}}` prints as `{}`, and `{e}` is the hole.
  -- Exactly what `print` did, and the reason the two-argument
  -- `println!("{}", e)` is deliberately unspellable.
  print "a literal {{}} brace"

  -- `assert!` keeps the rewrite the retired keyword had: a comparison becomes
  -- `assert_eq!`, which prints **both values** when they differ where
  -- `assert!` prints only the expression. Plan 64 §11.2 is the finding —
  -- retiring the keyword into the general macro path without this would be a
  -- regression in diagnostic quality.
  assert $ a + 1 == b
  assert $ a < b

  -- `format!` is the same call in expression position.
  joined = format "{a}-{b}"
  print "{joined}"

  -- The panic family, as the macros they always were. Three were emitter
  -- special cases on a bare name until plan 64; `todo!` is now the spelling
  -- and `todo` is `VLT0118`.
  guarded =
    | a > b = unreachable!
    | _     = a + b
  print "{guarded}"

  -- A multi-line argument, closed by layout. Plan 64 §11.1 owed a probe here
  -- and the probe answered no work: plan 55 leaf 1 made an indented block an
  -- expression, so an argument that is one needs nothing from this row.
  sum = loud $
    first  = a * 10
    second = b * 10
    first + second
  print "{sum}"

  -- The escape hatch, for input that is **not a Voltaic expression**. A
  -- token-stream DSL's tokens *are* its input, so no value-passing shape can
  -- carry them — plan 64 §1.4. Plan 45 leaf 1 shipped the `"""` string form
  -- as an item; leaf 4 added this expression position and the layout body.
  hatched = rust
    [1, 2, 3].iter().copied().max().unwrap_or(0)
  print "{hatched}"
```
